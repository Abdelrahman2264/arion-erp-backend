-- =============================================================================
-- usp_ConfirmSalesOrder
-- Module: 05_Sales
-- Confirms a Draft or OnHold dbo.SalesOrder (sets StatusId & ConfirmedAt).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ConfirmSalesOrder
    @SalesOrderId   BIGINT,
    @ActorUserId    BIGINT,
    @Reason         NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @FacId BIGINT, @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @FacId = so.OwningFactoryId, @CurrentCode = sd.Code
        FROM dbo.SalesOrder AS so WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = so.StatusId AND sd.IsDeleted = 0
        WHERE so.Id = @SalesOrderId AND so.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51531, N'SalesOrder does not exist.', 1;
        IF @CurrentCode NOT IN (N'Draft', N'OnHold')
            THROW 51532, N'Only Draft or OnHold SalesOrders can be confirmed.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'SalesOrder',
            @RecordId             = @SalesOrderId,
            @FromStatusCode       = @CurrentCode,
            @ToStatusCode         = N'Confirmed',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FacId,
            @Reason               = @Reason,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.SalesOrder
        SET StatusId    = @ToStatusId,
            ConfirmedAt = SYSUTCDATETIME(),
            HoldReason  = NULL,
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @SalesOrderId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
