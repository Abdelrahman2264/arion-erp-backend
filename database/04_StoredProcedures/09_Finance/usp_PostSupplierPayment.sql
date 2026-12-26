-- =============================================================================
-- usp_PostSupplierPayment
-- Module: 09_Finance
-- Posts an Approved supplier dbo.Payment and optionally settles it against a
-- dbo.SupplierInvoice via dbo.SupplierSettlement, updating OutstandingAmount/status.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostSupplierPayment
    @PaymentId          BIGINT,
    @SupplierInvoiceId  BIGINT        = NULL,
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

        IF @CurrentCode IS NULL THROW 51941, N'Payment does not exist.', 1;
        IF @CurrentCode <> N'Approved' THROW 51942, N'Only Approved payments can be posted.', 1;

        IF @SupplierInvoiceId IS NOT NULL
        BEGIN
            DECLARE @Alloc DECIMAL(18,2) = ISNULL(@AllocatedAmount, @PayAmt);

            SELECT @InvOut = si.OutstandingAmount, @InvStatus = sd.Code
            FROM dbo.SupplierInvoice AS si WITH (UPDLOCK, HOLDLOCK)
            INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = si.StatusId AND sd.IsDeleted = 0
            WHERE si.Id = @SupplierInvoiceId AND si.IsDeleted = 0;

            IF @InvOut IS NULL THROW 51943, N'SupplierInvoice does not exist.', 1;
            IF @Alloc <= 0 OR @Alloc > @InvOut
                THROW 51944, N'AllocatedAmount must be > 0 and <= SupplierInvoice OutstandingAmount.', 1;

            INSERT INTO dbo.SupplierSettlement
                (SupplierInvoiceId, PaymentId, AllocationDate, AllocatedAmount, AllocatedAmountBase,
                 RealisedFxDifferenceBase, CreatedById)
            VALUES
                (@SupplierInvoiceId, @PaymentId, CAST(SYSUTCDATETIME() AS DATE), @Alloc, @Alloc * @PayRate,
                 0, @ActorUserId);

            SET @TargetInvStatus = CASE WHEN (@InvOut - @Alloc) = 0 THEN N'Paid' ELSE N'PartiallyPaid' END;

            IF @TargetInvStatus <> @InvStatus
            BEGIN
                EXEC dbo.usp_ChangeDocumentStatus
                    @DocumentTypeCode     = N'SupplierInvoice',
                    @RecordId             = @SupplierInvoiceId,
                    @FromStatusCode       = @InvStatus,
                    @ToStatusCode         = @TargetInvStatus,
                    @ActorUserId          = @ActorUserId,
                    @FactoryId            = @FacId,
                    @ToStatusId           = @ToStatusId OUTPUT,
                    @StatusHistoryEntryId = @HistId OUTPUT;
            END
            ELSE
                SELECT @ToStatusId = StatusId FROM dbo.SupplierInvoice WHERE Id = @SupplierInvoiceId;

            UPDATE dbo.SupplierInvoice
            SET OutstandingAmount = OutstandingAmount - @Alloc,
                StatusId          = @ToStatusId,
                UpdatedAt         = SYSUTCDATETIME(),
                UpdatedById       = @ActorUserId
            WHERE Id = @SupplierInvoiceId;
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
