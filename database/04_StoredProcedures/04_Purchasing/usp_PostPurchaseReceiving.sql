-- =============================================================================
-- usp_PostPurchaseReceiving
-- Module: 04_Purchasing
-- Posts a GoodsReceipt line into QualityHold stock, increments
-- PurchaseOrderLine.ReceivedQuantity, and updates PO status to
-- PartiallyReceived or Received (supports partial receipts).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostPurchaseReceiving
    @GoodsReceiptId     BIGINT,
    @ActorUserId        BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    DECLARE @PoId BIGINT, @WhId BIGINT, @FacId BIGINT, @GrDocTypeId BIGINT;
    DECLARE @PoStatusCode NVARCHAR(40), @TargetPoStatus NVARCHAR(40);
    DECLARE @QhStatusId BIGINT, @MvId BIGINT, @EffCost DECIMAL(18,4);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT
            @PoId        = gr.PurchaseOrderId,
            @WhId        = gr.WarehouseId,
            @FacId       = gr.FactoryId,
            @GrDocTypeId = gr.StatusDocumentTypeId
        FROM dbo.GoodsReceipt AS gr WITH (UPDLOCK, HOLDLOCK)
        WHERE gr.Id = @GoodsReceiptId AND gr.IsDeleted = 0;

        IF @PoId IS NULL THROW 51431, N'GoodsReceipt not found or not linked to a PurchaseOrder.', 1;

        SELECT @QhStatusId = Id FROM dbo.StockStatus WHERE Code = N'QualityHold' AND IsDeleted = 0;
        IF @QhStatusId IS NULL THROW 51432, N'StockStatus QualityHold is not seeded.', 1;

        SELECT @PoStatusCode = sd.Code
        FROM dbo.PurchaseOrder AS po WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = po.StatusId AND sd.IsDeleted = 0
        WHERE po.Id = @PoId AND po.IsDeleted = 0;

        IF @PoStatusCode NOT IN (N'SupplierConfirmed', N'PartiallyReceived')
            THROW 51433, N'PurchaseOrder must be SupplierConfirmed or PartiallyReceived to receive goods.', 1;

        -- Validate no over-receipt
        IF EXISTS (
            SELECT 1
            FROM dbo.GoodsReceiptLine AS grl
            INNER JOIN dbo.PurchaseOrderLine AS pol ON pol.Id = grl.PurchaseOrderLineId AND pol.IsDeleted = 0
            WHERE grl.GoodsReceiptId = @GoodsReceiptId
              AND grl.IsDeleted = 0
              AND (pol.ReceivedQuantity + grl.ReceivedQuantity) > pol.Quantity
        )
            THROW 51434, N'Receiving quantity exceeds remaining ordered quantity on PurchaseOrderLine.', 1;

        DECLARE @ItemId BIGINT, @BatchId BIGINT, @LocId BIGINT, @Qty DECIMAL(18,3), @PoLineId BIGINT, @UnitPrice DECIMAL(18,4);

        DECLARE GrCur CURSOR LOCAL FAST_FORWARD FOR
            SELECT grl.ItemId, grl.StockBatchId, grl.StorageLocationId, grl.ReceivedQuantity,
                   grl.PurchaseOrderLineId, pol.UnitPrice
            FROM dbo.GoodsReceiptLine AS grl
            INNER JOIN dbo.PurchaseOrderLine AS pol ON pol.Id = grl.PurchaseOrderLineId AND pol.IsDeleted = 0
            WHERE grl.GoodsReceiptId = @GoodsReceiptId AND grl.IsDeleted = 0 AND grl.ReceivedQuantity > 0;

        OPEN GrCur;
        FETCH NEXT FROM GrCur INTO @ItemId, @BatchId, @LocId, @Qty, @PoLineId, @UnitPrice;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.usp_PostStockMovement
                @ItemId                = @ItemId,
                @WarehouseId           = @WhId,
                @StorageLocationId     = @LocId,
                @StockBatchId          = @BatchId,
                @FromStockStatusId     = NULL,
                @ToStockStatusId       = @QhStatusId,
                @MovementType          = N'PurchaseReceipt',
                @Quantity              = @Qty,
                @UnitCostBase          = @UnitPrice,
                @SourceDocumentTypeId  = @GrDocTypeId,
                @SourceRecordId        = @GoodsReceiptId,
                @ActorUserId           = @ActorUserId,
                @StockMovementId       = @MvId OUTPUT,
                @EffectiveUnitCostBase = @EffCost OUTPUT;

            UPDATE dbo.PurchaseOrderLine
            SET ReceivedQuantity = ReceivedQuantity + @Qty,
                UpdatedAt        = SYSUTCDATETIME(),
                UpdatedById      = @ActorUserId
            WHERE Id = @PoLineId;

            FETCH NEXT FROM GrCur INTO @ItemId, @BatchId, @LocId, @Qty, @PoLineId, @UnitPrice;
        END
        CLOSE GrCur; DEALLOCATE GrCur;

        SET @TargetPoStatus = CASE
            WHEN EXISTS (SELECT 1 FROM dbo.PurchaseOrderLine WHERE PurchaseOrderId = @PoId AND IsDeleted = 0 AND ReceivedQuantity < Quantity)
                THEN N'PartiallyReceived'
            ELSE N'Received'
        END;

        IF @TargetPoStatus <> @PoStatusCode
        BEGIN
            EXEC dbo.usp_ChangeDocumentStatus
                @DocumentTypeCode     = N'PurchaseOrder',
                @RecordId             = @PoId,
                @FromStatusCode       = @PoStatusCode,
                @ToStatusCode         = @TargetPoStatus,
                @ActorUserId          = @ActorUserId,
                @FactoryId            = @FacId,
                @ToStatusId           = @ToStatusId OUTPUT,
                @StatusHistoryEntryId = @HistId OUTPUT;

            UPDATE dbo.PurchaseOrder
            SET StatusId = @ToStatusId, UpdatedAt = SYSUTCDATETIME(), UpdatedById = @ActorUserId
            WHERE Id = @PoId;
        END

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'GrCur') >= 0 BEGIN CLOSE GrCur; DEALLOCATE GrCur; END
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
