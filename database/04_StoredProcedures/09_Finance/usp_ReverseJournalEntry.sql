-- =============================================================================
-- usp_ReverseJournalEntry
-- Module: 09_Finance
-- Creates a new immutable reversing dbo.JournalEntry swapping Debit/Credit
-- lines of the original entry (FIN-017). Never alters posted rows.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ReverseJournalEntry
    @OriginalJournalEntryId BIGINT,
    @ReversalDate           DATE            = NULL,
    @Reason                 NVARCHAR(300),
    @ActorUserId            BIGINT,
    @ReversalJournalEntryId BIGINT          OUTPUT,
    @ReversalEntryNumber    NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Reason IS NULL OR LEN(LTRIM(RTRIM(@Reason))) = 0
        THROW 51921, N'A reason is required to reverse a JournalEntry.', 1;

    IF EXISTS (SELECT 1 FROM dbo.JournalEntry WHERE ReversesJournalEntryId = @OriginalJournalEntryId)
        THROW 51922, N'This JournalEntry has already been reversed.', 1;

    DECLARE @OrigEntryNum NVARCHAR(30), @EventTypeId BIGINT, @SrcDocTypeId BIGINT, @SrcRecId BIGINT;
    DECLARE @FactoryId BIGINT, @CurrencyId BIGINT, @ExRate DECIMAL(18,8);
    DECLARE @TotDebit DECIMAL(18,2), @TotCredit DECIMAL(18,2);

    SELECT
        @OrigEntryNum = je.EntryNumber,
        @EventTypeId  = je.EventTypeId,
        @SrcDocTypeId = je.SourceDocumentTypeId,
        @SrcRecId     = je.SourceRecordId,
        @FactoryId    = je.FactoryId,
        @CurrencyId   = je.CurrencyId,
        @ExRate       = je.ExchangeRate,
        @TotDebit     = je.TotalDebitBase,
        @TotCredit    = je.TotalCreditBase
    FROM dbo.JournalEntry AS je
    WHERE je.Id = @OriginalJournalEntryId;

    IF @OrigEntryNum IS NULL THROW 51923, N'Original JournalEntry does not exist.', 1;

    DECLARE @EffDate DATE = ISNULL(@ReversalDate, CAST(SYSUTCDATETIME() AS DATE));
    DECLARE @FiscalPeriodId BIGINT, @PeriodStatus NVARCHAR(40);

    SELECT @FiscalPeriodId = fp.Id, @PeriodStatus = sd.Code
    FROM dbo.FiscalPeriod AS fp
    INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = fp.StatusId AND sd.IsDeleted = 0
    WHERE @EffDate BETWEEN fp.StartDate AND fp.EndDate AND fp.IsDeleted = 0;

    IF @FiscalPeriodId IS NULL OR @PeriodStatus NOT IN (N'Open', N'Reopened')
        THROW 51924, N'ReversalDate must fall inside an Open or Reopened FiscalPeriod.', 1;

    DECLARE @OwnTran BIT = 0, @Val BIGINT, @Num NVARCHAR(60), @Now DATETIME2(3) = SYSUTCDATETIME();

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'JournalEntry',
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @ReversalEntryNumber = LEFT(@Num, 30);

        INSERT INTO dbo.JournalEntry
            (EntryNumber, EntryDate, FiscalPeriodId, EventTypeId, SourceDocumentTypeId,
             SourceRecordId, FactoryId, Description, CurrencyId, ExchangeRate,
             TotalDebitBase, TotalCreditBase, ReversesJournalEntryId, IsSimulated,
             CreatedAt, CreatedById)
        VALUES
            (@ReversalEntryNumber, @EffDate, @FiscalPeriodId, @EventTypeId, @SrcDocTypeId,
             @SrcRecId, @FactoryId, LEFT(N'Reversal of ' + @OrigEntryNum + N': ' + @Reason, 300),
             @CurrencyId, @ExRate, @TotCredit, @TotDebit, @OriginalJournalEntryId, 0,
             @Now, @ActorUserId);

        SET @ReversalJournalEntryId = SCOPE_IDENTITY();

        INSERT INTO dbo.JournalLine
            (JournalEntryId, AccountId, CostCenterId, DebitBase, CreditBase,
             OriginalAmount, OriginalCurrencyId, ExchangeRate, TaxCodeId, Description,
             CreatedAt, CreatedById)
        SELECT
            @ReversalJournalEntryId,
            jl.AccountId,
            jl.CostCenterId,
            jl.CreditBase,
            jl.DebitBase,
            CASE WHEN jl.OriginalAmount IS NOT NULL THEN -jl.OriginalAmount ELSE NULL END,
            jl.OriginalCurrencyId,
            jl.ExchangeRate,
            jl.TaxCodeId,
            LEFT(N'Reversal: ' + ISNULL(jl.Description, N''), 300),
            @Now,
            @ActorUserId
        FROM dbo.JournalLine AS jl
        WHERE jl.JournalEntryId = @OriginalJournalEntryId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
