-- =============================================================================
-- usp_PostStockAdjustment
-- Module: 03_Inventory
-- Posts an Approved dbo.StockAdjustment by applying each line's QuantityChange
-- through usp_PostStockMovement (positive = receipt, negative = issue).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostStockAdjustment
    @StockAdjustmentId  BIGINT,
    @ActorUserId        BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    DECLARE @WarehouseId BIGINT, @FactoryId BIGINT, @DocTypeId BIGINT;
    DECLARE @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        SELECT
            @WarehouseId = sa.WarehouseId,
            @FactoryId   = sa.FactoryId,
            @DocTypeId   = sa.StatusDocumentTypeId,
            @CurrentCode = sd.Code
        FROM dbo.StockAdjustment AS sa WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd
            ON sd.Id = sa.StatusId AND sd.IsDeleted = 0
        WHERE sa.Id = @StockAdjustmentId AND sa.IsDeleted = 0;

        IF @CurrentCode IS NULL
            THROW 51351, N'StockAdjustment does not exist.', 1;

        IF @CurrentCode <> N'Approved'
            THROW 51352, N'Only Approved StockAdjustment documents can be posted (INV-016).', 1;

        DECLARE @ItemId BIGINT, @BatchId BIGINT, @StatusId BIGINT;
        DECLARE @QtyChg DECIMAL(18,3), @UnitCost DECIMAL(18,4);
        DECLARE @AbsQty DECIMAL(18,3), @MvId BIGINT, @EffCost DECIMAL(18,4);

        DECLARE AdjCur CURSOR LOCAL FAST_FORWARD FOR
            SELECT l.ItemId, l.StockBatchId, l.StockStatusId, l.QuantityChange, l.UnitCostBase
            FROM dbo.StockAdjustmentLine AS l
            WHERE l.StockAdjustmentId = @StockAdjustmentId
              AND l.IsDeleted = 0
              AND l.QuantityChange <> 0
            ORDER BY l.Id;

        OPEN AdjCur;
        FETCH NEXT FROM AdjCur INTO @ItemId, @BatchId, @StatusId, @QtyChg, @UnitCost;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @AbsQty = ABS(@QtyChg);

            IF @QtyChg > 0
            BEGIN
                EXEC dbo.usp_PostStockMovement
                    @ItemId                = @ItemId,
                    @WarehouseId           = @WarehouseId,
                    @StockBatchId          = @BatchId,
                    @FromStockStatusId     = NULL,
                    @ToStockStatusId       = @StatusId,
                    @MovementType          = N'AdjustmentIn',
                    @Quantity              = @AbsQty,
                    @UnitCostBase          = @UnitCost,
                    @SourceDocumentTypeId  = @DocTypeId,
                    @SourceRecordId        = @StockAdjustmentId,
                    @ActorUserId           = @ActorUserId,
                    @StockMovementId       = @MvId OUTPUT,
                    @EffectiveUnitCostBase = @EffCost OUTPUT;
            END
            ELSE
            BEGIN
                EXEC dbo.usp_PostStockMovement
                    @ItemId                = @ItemId,
                    @WarehouseId           = @WarehouseId,
                    @StockBatchId          = @BatchId,
                    @FromStockStatusId     = @StatusId,
                    @ToStockStatusId       = NULL,
                    @MovementType          = N'AdjustmentOut',
                    @Quantity              = @AbsQty,
                    @UnitCostBase          = @UnitCost,
                    @SourceDocumentTypeId  = @DocTypeId,
                    @SourceRecordId        = @StockAdjustmentId,
                    @ActorUserId           = @ActorUserId,
                    @StockMovementId       = @MvId OUTPUT,
                    @EffectiveUnitCostBase = @EffCost OUTPUT;
            END

            FETCH NEXT FROM AdjCur INTO @ItemId, @BatchId, @StatusId, @QtyChg, @UnitCost;
        END

        CLOSE AdjCur;
        DEALLOCATE AdjCur;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'StockAdjustment',
            @RecordId             = @StockAdjustmentId,
            @FromStatusCode       = N'Approved',
            @ToStatusCode         = N'Posted',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FactoryId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.StockAdjustment
        SET StatusId    = @ToStatusId,
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @StockAdjustmentId;

        IF @OwnTran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'AdjCur') >= 0
        BEGIN
            CLOSE AdjCur;
            DEALLOCATE AdjCur;
        END
        IF @OwnTran = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
