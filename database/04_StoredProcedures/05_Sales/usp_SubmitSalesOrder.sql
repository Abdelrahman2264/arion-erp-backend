-- =============================================================================
-- usp_SubmitSalesOrder
-- Module: 05_Sales
-- Submits a Draft SalesOrder: checks credit limit and moves it to Confirmed
-- or OnHold (SAL-006 / SAL-008).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_SubmitSalesOrder
    @SalesOrderId   BIGINT,
    @ActorUserId    BIGINT,
    @NewStatusCode  NVARCHAR(40) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @CustId BIGINT, @FacId BIGINT, @TotalBase DECIMAL(18,2), @CurrentCode NVARCHAR(40);
    DECLARE @WithinCredit BIT, @AvailCredit DECIMAL(18,2);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT
            @CustId      = so.CustomerCompanyId,
            @FacId       = so.OwningFactoryId,
            @TotalBase   = so.TotalAmountBase,
            @CurrentCode = sd.Code
        FROM dbo.SalesOrder AS so WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = so.StatusId AND sd.IsDeleted = 0
        WHERE so.Id = @SalesOrderId AND so.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51521, N'SalesOrder does not exist.', 1;
        IF @CurrentCode <> N'Draft' THROW 51522, N'Only Draft SalesOrders can be submitted.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.SalesOrderLine WHERE SalesOrderId = @SalesOrderId AND IsDeleted = 0)
            THROW 51523, N'SalesOrder must have at least one line.', 1;

        EXEC dbo.usp_CheckCustomerCredit
            @CustomerCompanyId    = @CustId,
            @AdditionalAmountBase = @TotalBase,
            @IsWithinCreditLimit  = @WithinCredit OUTPUT,
            @AvailableCreditBase  = @AvailCredit OUTPUT;

        SET @NewStatusCode = CASE WHEN @WithinCredit = 1 THEN N'Confirmed' ELSE N'OnHold' END;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'SalesOrder',
            @RecordId             = @SalesOrderId,
            @FromStatusCode       = N'Draft',
            @ToStatusCode         = @NewStatusCode,
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FacId,
            @Reason               = CASE WHEN @WithinCredit = 0 THEN N'Customer credit limit exceeded' ELSE NULL END,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.SalesOrder
        SET StatusId    = @ToStatusId,
            ConfirmedAt = CASE WHEN @NewStatusCode = N'Confirmed' THEN SYSUTCDATETIME() ELSE ConfirmedAt END,
            HoldReason  = CASE WHEN @NewStatusCode = N'OnHold' THEN N'Customer credit limit exceeded' ELSE NULL END,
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
