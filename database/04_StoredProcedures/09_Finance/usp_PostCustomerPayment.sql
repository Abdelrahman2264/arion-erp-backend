-- =============================================================================
-- usp_PostCustomerPayment
-- Module: 09_Finance
-- Posts an Approved customer dbo.Payment and optionally settles it against a
-- dbo.SalesInvoice via dbo.SalesSettlement, updating OutstandingAmount/status.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostCustomerPayment
    @PaymentId          BIGINT,
    @SalesInvoiceId     BIGINT        = NULL,
    @AllocatedAmount    DECIMAL(18,2) = NULL,
    @ActorUserId        BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @FacId BIGINT, @CurrentCode NVARCHAR(40), @PayAmt DECIMAL(18,2), @PayRate DECIMAL(18,8);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT, @InvOut DECIMAL(18,2), @InvStatus NVARCHAR(40), @TargetInvStatus NVARCHAR(40);

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT
            @FacId       = p.FactoryId,
            @PayAmt      = p.Amount,
            @PayRate     = p.ExchangeRate,
            @CurrentCode = sd.Code
        FROM dbo.Payment AS p WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = p.StatusId AND sd.IsDeleted = 0
        WHERE p.Id = @PaymentId AND p.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51931, N'Payment does not exist.', 1;
        IF @CurrentCode <> N'Approved' THROW 51932, N'Only Approved payments can be posted.', 1;

        IF @SalesInvoiceId IS NOT NULL
        BEGIN
            DECLARE @Alloc DECIMAL(18,2) = ISNULL(@AllocatedAmount, @PayAmt);

            SELECT @InvOut = si.OutstandingAmount, @InvStatus = sd.Code
            FROM dbo.SalesInvoice AS si WITH (UPDLOCK, HOLDLOCK)
            INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = si.StatusId AND sd.IsDeleted = 0
            WHERE si.Id = @SalesInvoiceId AND si.IsDeleted = 0;

            IF @InvOut IS NULL THROW 51933, N'SalesInvoice does not exist.', 1;
            IF @Alloc <= 0 OR @Alloc > @InvOut
                THROW 51934, N'AllocatedAmount must be > 0 and <= SalesInvoice OutstandingAmount.', 1;

            INSERT INTO dbo.SalesSettlement
                (SalesInvoiceId, PaymentId, AllocationDate, AllocatedAmount, AllocatedAmountBase,
                 RealisedFxDifferenceBase, CreatedById)
            VALUES
                (@SalesInvoiceId, @PaymentId, CAST(SYSUTCDATETIME() AS DATE), @Alloc, @Alloc * @PayRate,
                 0, @ActorUserId);

            SET @TargetInvStatus = CASE WHEN (@InvOut - @Alloc) = 0 THEN N'Paid' ELSE N'PartiallyPaid' END;

            IF @TargetInvStatus <> @InvStatus
            BEGIN
                EXEC dbo.usp_ChangeDocumentStatus
                    @DocumentTypeCode     = N'SalesInvoice',
                    @RecordId             = @SalesInvoiceId,
                    @FromStatusCode       = @InvStatus,
                    @ToStatusCode         = @TargetInvStatus,
                    @ActorUserId          = @ActorUserId,
                    @FactoryId            = @FacId,
                    @ToStatusId           = @ToStatusId OUTPUT,
                    @StatusHistoryEntryId = @HistId OUTPUT;
            END
            ELSE
                SELECT @ToStatusId = StatusId FROM dbo.SalesInvoice WHERE Id = @SalesInvoiceId;

            UPDATE dbo.SalesInvoice
            SET OutstandingAmount = OutstandingAmount - @Alloc,
                StatusId          = @ToStatusId,
                UpdatedAt         = SYSUTCDATETIME(),
                UpdatedById       = @ActorUserId
            WHERE Id = @SalesInvoiceId;
        END

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'Payment',
            @RecordId             = @PaymentId,
            @FromStatusCode       = N'Approved',
            @ToStatusCode         = N'Posted',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FacId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.Payment
        SET StatusId    = @ToStatusId,
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @PaymentId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
