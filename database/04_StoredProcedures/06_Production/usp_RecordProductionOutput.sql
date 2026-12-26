-- =============================================================================
-- usp_RecordProductionOutput
-- Module: 06_Production
-- Increments CompletedQuantity / ScrappedQuantity on ProductionOrder and
-- optionally posts finished-goods receipt movement into FinishedGoods stock.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RecordProductionOutput
    @ProductionOrderId  BIGINT,
    @WarehouseId        BIGINT,
    @CompletedDelta     DECIMAL(18,3),
    @ScrappedDelta      DECIMAL(18,3) = 0,
    @UnitCostBase       DECIMAL(18,4) = 0,
    @ActorUserId        BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @CompletedDelta < 0 OR @ScrappedDelta < 0 OR (@CompletedDelta + @ScrappedDelta) <= 0
        THROW 51651, N'CompletedDelta/ScrappedDelta must be non-negative with a positive sum.', 1;

    DECLARE @OwnTran BIT = 0, @ItemId BIGINT, @DocTypeId BIGINT, @FgStatusId BIGINT;
    DECLARE @CurrentCode NVARCHAR(40), @MvId BIGINT, @EffCost DECIMAL(18,4);

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT
            @ItemId      = pm.ItemId,
            @DocTypeId   = po.StatusDocumentTypeId,
            @CurrentCode = sd.Code
        FROM dbo.ProductionOrder AS po WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.ProductModel AS pm ON pm.Id = po.ProductModelId AND pm.IsDeleted = 0
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = po.StatusId AND sd.IsDeleted = 0
        WHERE po.Id = @ProductionOrderId AND po.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51652, N'ProductionOrder does not exist.', 1;
        IF @CurrentCode <> N'InProgress'
            THROW 51653, N'ProductionOrder must be InProgress to record output.', 1;

        IF @CompletedDelta > 0
        BEGIN
            SELECT @FgStatusId = Id FROM dbo.StockStatus WHERE Code = N'FinishedGoods' AND IsDeleted = 0;

            EXEC dbo.usp_PostStockMovement
                @ItemId                = @ItemId,
                @WarehouseId           = @WarehouseId,
                @FromStockStatusId     = NULL,
                @ToStockStatusId       = @FgStatusId,
                @MovementType          = N'ProductionReceipt',
                @Quantity              = @CompletedDelta,
                @UnitCostBase          = @UnitCostBase,
                @SourceDocumentTypeId  = @DocTypeId,
                @SourceRecordId        = @ProductionOrderId,
                @ActorUserId           = @ActorUserId,
                @StockMovementId       = @MvId OUTPUT,
                @EffectiveUnitCostBase = @EffCost OUTPUT;
        END

        UPDATE dbo.ProductionOrder
        SET CompletedQuantity = CompletedQuantity + @CompletedDelta,
            ScrappedQuantity  = ScrappedQuantity + @ScrappedDelta,
            UpdatedAt         = SYSUTCDATETIME(),
            UpdatedById       = @ActorUserId
        WHERE Id = @ProductionOrderId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
