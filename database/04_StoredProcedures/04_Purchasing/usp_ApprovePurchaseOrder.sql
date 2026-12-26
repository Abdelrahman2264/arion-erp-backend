-- =============================================================================
-- usp_ApprovePurchaseOrder
-- Module: 04_Purchasing
-- Records supplier confirmation (Sent -> SupplierConfirmed) on a PO.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ApprovePurchaseOrder
    @PurchaseOrderId    BIGINT,
    @ActorUserId        BIGINT,
    @Reason             NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @FactoryId BIGINT, @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @FactoryId = po.FactoryId, @CurrentCode = sd.Code
        FROM dbo.PurchaseOrder AS po WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = po.StatusId AND sd.IsDeleted = 0
        WHERE po.Id = @PurchaseOrderId AND po.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51421, N'PurchaseOrder does not exist.', 1;
        IF @CurrentCode <> N'Sent' THROW 51422, N'Only Sent PurchaseOrders can be confirmed.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'PurchaseOrder',
            @RecordId             = @PurchaseOrderId,
            @FromStatusCode       = N'Sent',
            @ToStatusCode         = N'SupplierConfirmed',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FactoryId,
            @Reason               = @Reason,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.PurchaseOrder
        SET StatusId                       = @ToStatusId,
            SupplierSelectionConfirmedById = ISNULL(SupplierSelectionConfirmedById, @ActorUserId),
            SupplierSelectionConfirmedAt   = ISNULL(SupplierSelectionConfirmedAt, SYSUTCDATETIME()),
            SupplierConfirmedAt            = SYSUTCDATETIME(),
            UpdatedAt                      = SYSUTCDATETIME(),
            UpdatedById                    = @ActorUserId
        WHERE Id = @PurchaseOrderId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
