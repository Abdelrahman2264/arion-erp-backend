-- =============================================================================
-- usp_TransferStock
-- Module: 03_Inventory
-- Posts a Draft dbo.StockTransfer by executing paired outflow/inflow
-- usp_PostStockMovement calls between FromWarehouseId and ToWarehouseId.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_TransferStock
    @StockTransferId    BIGINT,
    @ActorUserId        BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    DECLARE @FromWh BIGINT, @ToWh BIGINT, @FromFac BIGINT;
    DECLARE @CurrentCode NVARCHAR(40);
    DECLARE @DocTypeId BIGINT;
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        SELECT
            @FromWh      = st.FromWarehouseId,
            @ToWh        = st.ToWarehouseId,
            @FromFac     = st.FromFactoryId,
            @DocTypeId   = st.StatusDocumentTypeId,
            @CurrentCode = sd.Code
        FROM dbo.StockTransfer AS st WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd
            ON sd.Id = st.StatusId AND sd.IsDeleted = 0
        WHERE st.Id = @StockTransferId AND st.IsDeleted = 0;

        IF @CurrentCode IS NULL
            THROW 51341, N'StockTransfer does not exist.', 1;

        IF @CurrentCode <> N'Draft'
            THROW 51342, N'Only Draft StockTransfer documents can be posted.', 1;

        IF @FromWh = @ToWh
            THROW 51343, N'Source and destination warehouses must differ.', 1;

        DECLARE @ItemId BIGINT, @BatchId BIGINT, @StatusId BIGINT, @Qty DECIMAL(18,3);
        DECLARE @MvOut BIGINT, @MvIn BIGINT, @EffCost DECIMAL(18,4);

        DECLARE LineCur CURSOR LOCAL FAST_FORWARD FOR
            SELECT l.ItemId, l.StockBatchId, l.StockStatusId, l.Quantity
            FROM dbo.StockTransferLine AS l
            WHERE l.StockTransferId = @StockTransferId
              AND l.IsDeleted = 0
            ORDER BY l.Id;

        OPEN LineCur;
        FETCH NEXT FROM LineCur INTO @ItemId, @BatchId, @StatusId, @Qty;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.usp_PostStockMovement
                @ItemId                = @ItemId,
                @WarehouseId           = @FromWh,
                @StockBatchId          = @BatchId,
                @FromStockStatusId     = @StatusId,
                @ToStockStatusId       = NULL,
                @MovementType          = N'TransferOut',
                @Quantity              = @Qty,
                @SourceDocumentTypeId  = @DocTypeId,
                @SourceRecordId        = @StockTransferId,
                @ActorUserId           = @ActorUserId,
                @StockMovementId       = @MvOut OUTPUT,
                @EffectiveUnitCostBase = @EffCost OUTPUT;

            EXEC dbo.usp_PostStockMovement
                @ItemId                = @ItemId,
                @WarehouseId           = @ToWh,
                @StockBatchId          = @BatchId,
                @FromStockStatusId     = NULL,
                @ToStockStatusId       = @StatusId,
                @MovementType          = N'TransferIn',
                @Quantity              = @Qty,
                @UnitCostBase          = @EffCost,
                @SourceDocumentTypeId  = @DocTypeId,
                @SourceRecordId        = @StockTransferId,
                @ActorUserId           = @ActorUserId,
                @StockMovementId       = @MvIn OUTPUT,
                @EffectiveUnitCostBase = @EffCost OUTPUT;

            FETCH NEXT FROM LineCur INTO @ItemId, @BatchId, @StatusId, @Qty;
        END

        CLOSE LineCur;
        DEALLOCATE LineCur;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'StockTransfer',
            @RecordId             = @StockTransferId,
            @FromStatusCode       = N'Draft',
            @ToStatusCode         = N'Posted',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FromFac,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.StockTransfer
        SET StatusId    = @ToStatusId,
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @StockTransferId;

        IF @OwnTran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'LineCur') >= 0
        BEGIN
            CLOSE LineCur;
            DEALLOCATE LineCur;
        END
        IF @OwnTran = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
