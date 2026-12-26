-- =============================================================================
-- usp_SubmitPurchaseOrder
-- Module: 04_Purchasing
-- Sends a Draft dbo.PurchaseOrder (Draft -> Sent) after validating lines exist.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_SubmitPurchaseOrder
    @PurchaseOrderId    BIGINT,
    @ActorUserId        BIGINT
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

        IF @CurrentCode IS NULL THROW 51411, N'PurchaseOrder does not exist.', 1;
        IF @CurrentCode <> N'Draft' THROW 51412, N'Only Draft PurchaseOrders can be submitted.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.PurchaseOrderLine WHERE PurchaseOrderId = @PurchaseOrderId AND IsDeleted = 0)
            THROW 51413, N'PurchaseOrder must contain at least one line before submission.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'PurchaseOrder',
            @RecordId             = @PurchaseOrderId,
            @FromStatusCode       = N'Draft',
            @ToStatusCode         = N'Sent',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FactoryId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.PurchaseOrder
        SET StatusId    = @ToStatusId,
            SentAt      = SYSUTCDATETIME(),
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @PurchaseOrderId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
