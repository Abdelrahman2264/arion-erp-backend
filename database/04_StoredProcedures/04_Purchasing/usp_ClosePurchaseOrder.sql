-- =============================================================================
-- usp_ClosePurchaseOrder
-- Module: 04_Purchasing
-- Closes a Paid or Returned dbo.PurchaseOrder.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ClosePurchaseOrder
    @PurchaseOrderId    BIGINT,
    @ActorUserId        BIGINT,
    @Reason             NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @FacId BIGINT, @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @FacId = po.FactoryId, @CurrentCode = sd.Code
        FROM dbo.PurchaseOrder AS po WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = po.StatusId AND sd.IsDeleted = 0
        WHERE po.Id = @PurchaseOrderId AND po.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51451, N'PurchaseOrder does not exist.', 1;
        IF @CurrentCode NOT IN (N'Paid', N'Returned')
            THROW 51452, N'Only Paid or Returned PurchaseOrders can be closed.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'PurchaseOrder',
            @RecordId             = @PurchaseOrderId,
            @FromStatusCode       = @CurrentCode,
            @ToStatusCode         = N'Closed',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FacId,
            @Reason               = @Reason,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.PurchaseOrder
        SET StatusId = @ToStatusId, UpdatedAt = SYSUTCDATETIME(), UpdatedById = @ActorUserId
        WHERE Id = @PurchaseOrderId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
