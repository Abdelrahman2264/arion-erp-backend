-- =============================================================================
-- usp_PostStockMovement
-- Module: 03_Inventory
-- Atomically posts an immutable dbo.StockMovement, updates dbo.StockBalance
-- (preventing negative stock), and maintains FIFO dbo.CostLayer balances.
--   * Receipt/inflow (FromStockStatusId IS NULL, ToStockStatusId IS NOT NULL):
--       increases balance at ToStockStatusId and creates a new CostLayer.
--   * Issue/outflow (FromStockStatusId IS NOT NULL, ToStockStatusId IS NULL):
--       validates and decreases balance at FromStockStatusId and consumes FIFO
--       CostLayer rows (oldest ReceivedAt first) when unit cost is not fixed.
--   * Status change (both FromStockStatusId and ToStockStatusId NOT NULL):
--       atomically moves quantity from FromStockStatusId to ToStockStatusId.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostStockMovement
    @ItemId                 BIGINT,
    @WarehouseId            BIGINT,
    @StorageLocationId      BIGINT          = NULL,
    @StockBatchId           BIGINT          = NULL,
    @FromStockStatusId      BIGINT          = NULL,
    @ToStockStatusId        BIGINT          = NULL,
    @MovementType           NVARCHAR(24),
    @Quantity               DECIMAL(18,3),
    @UnitCostBase           DECIMAL(18,4)   = NULL,
    @SourceDocumentTypeId   BIGINT          = NULL,
    @SourceRecordId         BIGINT          = NULL,
    @JournalEntryId         BIGINT          = NULL,
    @ActorUserId            BIGINT,
    @StockMovementId        BIGINT          OUTPUT,
    @EffectiveUnitCostBase  DECIMAL(18,4)   OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Quantity IS NULL OR @Quantity <= 0
        THROW 51301, N'Movement Quantity must be greater than zero.', 1;

    IF @FromStockStatusId IS NULL AND @ToStockStatusId IS NULL
        THROW 51302, N'At least one of FromStockStatusId or ToStockStatusId must be specified.', 1;

    IF @ActorUserId IS NULL OR @ActorUserId <= 0
        THROW 51303, N'Valid ActorUserId is required.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Item AS i WHERE i.Id = @ItemId AND i.IsDeleted = 0)
        THROW 51304, N'Item does not exist.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Warehouse AS w WHERE w.Id = @WarehouseId AND w.IsDeleted = 0)
        THROW 51305, N'Warehouse does not exist.', 1;

    DECLARE @OwnTran BIT = 0;
    DECLARE @Now DATETIME2(3) = SYSUTCDATETIME();
    DECLARE @FromBalId BIGINT;
    DECLARE @FromQty DECIMAL(18,3);
    DECLARE @ToBalId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        /* "Valued" stock is physical stock that is not WIP. Cost layers follow it:
           leaving valued stock consumes layers, entering it creates one, and a move
           between two valued statuses changes neither. */
        DECLARE @FromValued BIT = 0, @ToValued BIT = 0;
        IF EXISTS (SELECT 1 FROM dbo.StockStatus WHERE Id = @FromStockStatusId AND IsPhysicalStock = 1 AND Code <> N'WIP')
            SET @FromValued = 1;
        IF EXISTS (SELECT 1 FROM dbo.StockStatus WHERE Id = @ToStockStatusId AND IsPhysicalStock = 1 AND Code <> N'WIP')
            SET @ToValued = 1;

        IF @FromStockStatusId IS NOT NULL
        BEGIN
            SELECT @FromBalId = sb.Id, @FromQty = sb.Quantity
            FROM dbo.StockBalance AS sb WITH (UPDLOCK, HOLDLOCK)
            WHERE sb.ItemId = @ItemId
              AND sb.WarehouseId = @WarehouseId
              AND ((@StorageLocationId IS NULL AND sb.StorageLocationId IS NULL) OR sb.StorageLocationId = @StorageLocationId)
              AND ((@StockBatchId IS NULL AND sb.StockBatchId IS NULL) OR sb.StockBatchId = @StockBatchId)
              AND sb.StockStatusId = @FromStockStatusId;

            IF @FromBalId IS NULL OR @FromQty < @Quantity
                THROW 51306, N'Insufficient stock balance; negative stock is not allowed (INV-017).', 1;

            UPDATE dbo.StockBalance SET Quantity = Quantity - @Quantity, UpdatedAt = @Now WHERE Id = @FromBalId;

            -- Issues and transfers must not take stock that is reserved for someone else.
            IF @MovementType IN (N'ProductionIssue', N'DispatchIssue', N'SparePartIssue', N'Transfer')
               AND EXISTS (SELECT 1 FROM dbo.StockStatus WHERE Id = @FromStockStatusId AND IsAvailableForPlanning = 1)
            BEGIN
                DECLARE @OnHand DECIMAL(18,3), @Reserved DECIMAL(18,3);
                SELECT @OnHand = ISNULL(SUM(sb.Quantity), 0)
                FROM dbo.StockBalance AS sb WITH (UPDLOCK, HOLDLOCK)
                JOIN dbo.StockStatus AS ss ON ss.Id = sb.StockStatusId AND ss.IsAvailableForPlanning = 1
                WHERE sb.ItemId = @ItemId AND sb.WarehouseId = @WarehouseId;

                SELECT @Reserved = ISNULL(SUM(r.Quantity), 0)
                FROM dbo.Reservation AS r WITH (UPDLOCK, HOLDLOCK)
                JOIN dbo.vw_StatusLookup AS st ON st.StatusId = r.StatusId AND st.StatusCode = N'Active'
                WHERE r.ItemId = @ItemId AND r.WarehouseId = @WarehouseId AND r.IsDeleted = 0;

                IF @OnHand < @Reserved
                    THROW 51307, N'The movement would take reserved stock.', 1;
            END
        END

        SET @EffectiveUnitCostBase = ISNULL(@UnitCostBase, 0);

        IF @FromValued = 1
        BEGIN
            DECLARE @Remaining DECIMAL(18,3) = @Quantity, @TotalCost DECIMAL(38,7) = 0;
            DECLARE @LayerId BIGINT, @LayerRemaining DECIMAL(18,3), @LayerCost DECIMAL(18,4), @Take DECIMAL(18,3);
            DECLARE @Consume BIT = CASE WHEN @ToValued = 1 THEN 0 ELSE 1 END;
            DECLARE @LastAt DATETIME2(3) = '0001-01-01', @LastId BIGINT = 0, @At DATETIME2(3);

            WHILE @Remaining > 0
            BEGIN
                SET @LayerId = NULL;
                SELECT TOP (1) @LayerId = cl.Id, @At = cl.ReceivedAt,
                       @LayerRemaining = cl.RemainingQuantity, @LayerCost = cl.UnitCostBase
                FROM dbo.CostLayer AS cl WITH (UPDLOCK, HOLDLOCK)
                WHERE cl.ItemId = @ItemId
                  AND cl.WarehouseId = @WarehouseId
                  AND ((@StockBatchId IS NULL AND cl.StockBatchId IS NULL) OR cl.StockBatchId = @StockBatchId)
                  AND cl.RemainingQuantity > 0
                  AND (cl.ReceivedAt > @LastAt OR (cl.ReceivedAt = @LastAt AND cl.Id > @LastId))
                ORDER BY cl.ReceivedAt, cl.Id;

                IF @LayerId IS NULL BREAK;
                SET @Take = CASE WHEN @LayerRemaining <= @Remaining THEN @LayerRemaining ELSE @Remaining END;
                IF @Consume = 1
                    UPDATE dbo.CostLayer SET RemainingQuantity = RemainingQuantity - @Take, UpdatedAt = @Now
                    WHERE Id = @LayerId;
                SET @TotalCost += @Take * @LayerCost;
                SET @Remaining -= @Take;
                SELECT @LastAt = @At, @LastId = @LayerId;
            END

            IF @Remaining > 0
                THROW 51308, N'Cost layers do not cover this quantity. Reconcile stock and cost layers first.', 1;
            -- FIFO cost always wins over a caller-supplied cost for stock that is already valued.
            SET @EffectiveUnitCostBase = CAST(@TotalCost / @Quantity AS DECIMAL(18,4));
        END
        ELSE IF @ToValued = 1 AND @UnitCostBase IS NULL
            THROW 51309, N'UnitCostBase is required when stock enters inventory.', 1;

        IF @ToStockStatusId IS NOT NULL
        BEGIN
            SELECT @ToBalId = sb.Id
            FROM dbo.StockBalance AS sb WITH (UPDLOCK, HOLDLOCK)
            WHERE sb.ItemId = @ItemId
              AND sb.WarehouseId = @WarehouseId
              AND ((@StorageLocationId IS NULL AND sb.StorageLocationId IS NULL) OR sb.StorageLocationId = @StorageLocationId)
              AND ((@StockBatchId IS NULL AND sb.StockBatchId IS NULL) OR sb.StockBatchId = @StockBatchId)
              AND sb.StockStatusId = @ToStockStatusId;

            IF @ToBalId IS NULL
            BEGIN
                INSERT INTO dbo.StockBalance
                    (ItemId, WarehouseId, StorageLocationId, StockBatchId, StockStatusId, Quantity, CreatedAt, UpdatedAt)
                VALUES
                    (@ItemId, @WarehouseId, @StorageLocationId, @StockBatchId, @ToStockStatusId, @Quantity, @Now, @Now);
            END
            ELSE
            BEGIN
                UPDATE dbo.StockBalance
                SET Quantity  = Quantity + @Quantity,
                    UpdatedAt = @Now
                WHERE Id = @ToBalId;
            END
        END

        -- 4. Insert immutable StockMovement record
        INSERT INTO dbo.StockMovement
            (ItemId, StockBatchId, WarehouseId, StorageLocationId,
             FromStockStatusId, ToStockStatusId, MovementType, Quantity,
             UnitCostBase, MovementAt, SourceDocumentTypeId, SourceRecordId,
             JournalEntryId, CreatedAt, CreatedById)
        VALUES
            (@ItemId, @StockBatchId, @WarehouseId, @StorageLocationId,
             @FromStockStatusId, @ToStockStatusId, @MovementType, @Quantity,
             @EffectiveUnitCostBase, @Now, @SourceDocumentTypeId, @SourceRecordId,
             @JournalEntryId, @Now, @ActorUserId);

        SET @StockMovementId = SCOPE_IDENTITY();

        -- 5. Create FIFO CostLayer for pure inflows
        IF @FromValued = 0 AND @ToValued = 1
        BEGIN
            INSERT INTO dbo.CostLayer
                (StockBatchId, WarehouseId, ItemId, ReceivedAt, OriginalQuantity, RemainingQuantity, UnitCostBase, SourceMovementId, CreatedAt, UpdatedAt)
            VALUES
                (@StockBatchId, @WarehouseId, @ItemId, @Now, @Quantity, @Quantity, @EffectiveUnitCostBase, @StockMovementId, @Now, @Now);
        END

        IF @OwnTran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
