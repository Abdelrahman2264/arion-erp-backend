-- =============================================================================
-- usp_PostStockCount
-- Module: 03_Inventory
-- Closes a Counted dbo.StockCount and, when variances exist, creates a Draft
-- dbo.StockAdjustment for Warehouse Manager approval (INV-021 / SEC-015).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostStockCount
    @StockCountId           BIGINT,
    @ReasonCodeValueId      BIGINT,
    @ActorUserId            BIGINT,
    @StockAdjustmentId      BIGINT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    DECLARE @WarehouseId BIGINT, @FactoryId BIGINT, @CurrentCode NVARCHAR(40);
    DECLARE @AdjDocTypeId BIGINT, @AdjDraftStatusId BIGINT;
    DECLARE @AdjNum NVARCHAR(60), @AdjVal BIGINT;
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        SELECT
            @WarehouseId = sc.WarehouseId,
            @FactoryId   = sc.FactoryId,
            @CurrentCode = sd.Code
        FROM dbo.StockCount AS sc WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd
            ON sd.Id = sc.StatusId AND sd.IsDeleted = 0
        WHERE sc.Id = @StockCountId AND sc.IsDeleted = 0;

        IF @CurrentCode IS NULL
            THROW 51361, N'StockCount does not exist.', 1;

        IF @CurrentCode <> N'Counted'
            THROW 51362, N'Only Counted StockCount documents can be posted/closed.', 1;

        SET @StockAdjustmentId = NULL;

        IF EXISTS (
            SELECT 1
            FROM dbo.StockCountLine AS l
            WHERE l.StockCountId = @StockCountId
              AND l.IsDeleted = 0
              AND l.DifferenceQuantity <> 0
        )
        BEGIN
            SELECT @AdjDocTypeId = dt.Id, @AdjDraftStatusId = sd.Id
            FROM dbo.DocumentType AS dt
            INNER JOIN dbo.StatusDefinition AS sd
                ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Draft' AND sd.IsDeleted = 0
            WHERE dt.Code = N'StockAdjustment' AND dt.IsDeleted = 0;

            EXEC dbo.usp_AllocateDocumentNumber
                @DocumentTypeCode = N'StockAdjustment',
                @ActorUserId      = @ActorUserId,
                @AllocatedValue   = @AdjVal OUTPUT,
                @DocumentNumber   = @AdjNum OUTPUT;

            INSERT INTO dbo.StockAdjustment
                (AdjustmentNumber, WarehouseId, FactoryId, StockCountId, ReasonId,
                 AdjustmentDate, StatusDocumentTypeId, StatusId, IsSimulated, CreatedById)
            VALUES
                (LEFT(@AdjNum, 30), @WarehouseId, @FactoryId, @StockCountId, @ReasonCodeValueId,
                 CAST(SYSUTCDATETIME() AS DATE), @AdjDocTypeId, @AdjDraftStatusId, 0, @ActorUserId);

            SET @StockAdjustmentId = SCOPE_IDENTITY();

            INSERT INTO dbo.StockAdjustmentLine
                (StockAdjustmentId, ItemId, StockBatchId, StockStatusId,
                 QuantityChange, UnitCostBase, ValueChangeBase, CreatedById)
            SELECT
                @StockAdjustmentId,
                l.ItemId,
                l.StockBatchId,
                l.StockStatusId,
                l.DifferenceQuantity,
                0,
                0,
                @ActorUserId
            FROM dbo.StockCountLine AS l
            WHERE l.StockCountId = @StockCountId
              AND l.IsDeleted = 0
              AND l.DifferenceQuantity <> 0;
        END

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'StockCount',
            @RecordId             = @StockCountId,
            @FromStatusCode       = N'Counted',
            @ToStatusCode         = N'Closed',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FactoryId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.StockCount
        SET StatusId    = @ToStatusId,
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @StockCountId;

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
