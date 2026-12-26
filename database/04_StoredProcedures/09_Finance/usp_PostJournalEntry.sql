-- =============================================================================
-- usp_PostJournalEntry
-- Module: 09_Finance
-- Atomically creates an immutable dbo.JournalEntry header with balanced
-- dbo.JournalLine rows in an Open/Reopened FiscalPeriod.
-- Accepts JSON array @LinesJson:
--   [{"AccountId":1,"CostCenterId":null,"DebitBase":100,"CreditBase":0,
--     "OriginalAmount":100,"OriginalCurrencyId":1,"ExchangeRate":1,
--     "TaxCodeId":null,"Description":"..."}]
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostJournalEntry
    @EntryDate              DATE,
    @EventTypeCode          NVARCHAR(100),
    @SourceDocumentTypeCode NVARCHAR(50)    = NULL,
    @SourceRecordId         BIGINT          = NULL,
    @FactoryId              BIGINT          = NULL,
    @CurrencyId             BIGINT,
    @ExchangeRate           DECIMAL(18,8)   = 1,
    @PostingRuleId          BIGINT          = NULL,
    @ReversesJournalEntryId BIGINT          = NULL,
    @Description            NVARCHAR(300)   = NULL,
    @LinesJson              NVARCHAR(MAX),
    @ActorUserId            BIGINT,
    @JournalEntryId         BIGINT          OUTPUT,
    @EntryNumber            NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF ISJSON(@LinesJson) <> 1
        THROW 51911, N'LinesJson must be valid JSON.', 1;

    DECLARE @FiscalPeriodId BIGINT, @PeriodStatus NVARCHAR(40);
    SELECT @FiscalPeriodId = fp.Id, @PeriodStatus = sd.Code
    FROM dbo.FiscalPeriod AS fp
    INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = fp.StatusId AND sd.IsDeleted = 0
    WHERE @EntryDate BETWEEN fp.StartDate AND fp.EndDate
      AND fp.IsDeleted = 0;

    IF @FiscalPeriodId IS NULL
        THROW 51912, N'No FiscalPeriod covers the specified EntryDate.', 1;

    IF @PeriodStatus NOT IN (N'Open', N'Reopened')
        THROW 51913, N'FiscalPeriod is closed/locked; posting is prohibited (FIN-020).', 1;

    DECLARE @EventTypeId BIGINT, @SourceDocTypeId BIGINT = NULL;
    SELECT @EventTypeId = Id FROM dbo.EventType WHERE Code = @EventTypeCode AND IsDeleted = 0;
    IF @EventTypeId IS NULL THROW 51914, N'EventType does not exist.', 1;

    IF @SourceDocumentTypeCode IS NOT NULL
        SELECT @SourceDocTypeId = Id FROM dbo.DocumentType WHERE Code = @SourceDocumentTypeCode AND IsDeleted = 0;

    DECLARE @Lines TABLE (
        AccountId          BIGINT        NOT NULL,
        CostCenterId       BIGINT        NULL,
        DebitBase          DECIMAL(18,2) NOT NULL,
        CreditBase         DECIMAL(18,2) NOT NULL,
        OriginalAmount     DECIMAL(18,2) NULL,
        OriginalCurrencyId BIGINT        NULL,
        ExchangeRate       DECIMAL(18,8) NULL,
        TaxCodeId          BIGINT        NULL,
        Description        NVARCHAR(300) NULL
    );

    INSERT INTO @Lines
    SELECT
        AccountId,
        CostCenterId,
        ISNULL(DebitBase, 0),
        ISNULL(CreditBase, 0),
        OriginalAmount,
        OriginalCurrencyId,
        ExchangeRate,
        TaxCodeId,
        Description
    FROM OPENJSON(@LinesJson)
    WITH (
        AccountId          BIGINT        '$.AccountId',
        CostCenterId       BIGINT        '$.CostCenterId',
        DebitBase          DECIMAL(18,2) '$.DebitBase',
        CreditBase         DECIMAL(18,2) '$.CreditBase',
        OriginalAmount     DECIMAL(18,2) '$.OriginalAmount',
        OriginalCurrencyId BIGINT        '$.OriginalCurrencyId',
        ExchangeRate       DECIMAL(18,8) '$.ExchangeRate',
        TaxCodeId          BIGINT        '$.TaxCodeId',
        Description        NVARCHAR(300) '$.Description'
    );

    DECLARE @TotalDebit DECIMAL(18,2), @TotalCredit DECIMAL(18,2), @LineCount INT;
    SELECT @TotalDebit = SUM(DebitBase), @TotalCredit = SUM(CreditBase), @LineCount = COUNT(*)
    FROM @Lines;

    IF @LineCount < 2
        THROW 51915, N'A JournalEntry requires at least two lines.', 1;

    IF @TotalDebit <= 0 OR @TotalDebit <> @TotalCredit
        THROW 51916, N'JournalEntry is unbalanced (TotalDebitBase must equal TotalCreditBase > 0).', 1;

    DECLARE @OwnTran BIT = 0, @Val BIGINT, @Num NVARCHAR(60), @Now DATETIME2(3) = SYSUTCDATETIME();

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'JournalEntry',
            @FiscalYear       = NULL,
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @EntryNumber = LEFT(@Num, 30);

        INSERT INTO dbo.JournalEntry
            (EntryNumber, EntryDate, FiscalPeriodId, EventTypeId, PostingRuleId,
             SourceDocumentTypeId, SourceRecordId, FactoryId, Description,
             CurrencyId, ExchangeRate, TotalDebitBase, TotalCreditBase,
             ReversesJournalEntryId, IsSimulated, CreatedAt, CreatedById)
        VALUES
            (@EntryNumber, @EntryDate, @FiscalPeriodId, @EventTypeId, @PostingRuleId,
             @SourceDocTypeId, @SourceRecordId, @FactoryId, @Description,
             @CurrencyId, @ExchangeRate, @TotalDebit, @TotalCredit,
             @ReversesJournalEntryId, 0, @Now, @ActorUserId);

        SET @JournalEntryId = SCOPE_IDENTITY();

        INSERT INTO dbo.JournalLine
            (JournalEntryId, AccountId, CostCenterId, DebitBase, CreditBase,
             OriginalAmount, OriginalCurrencyId, ExchangeRate, TaxCodeId, Description,
             CreatedAt, CreatedById)
        SELECT
            @JournalEntryId, AccountId, CostCenterId, DebitBase, CreditBase,
            OriginalAmount, OriginalCurrencyId, ExchangeRate, TaxCodeId, Description,
            @Now, @ActorUserId
        FROM @Lines;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
