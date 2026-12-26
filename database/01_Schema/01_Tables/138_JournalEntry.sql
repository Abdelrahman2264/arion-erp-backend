SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: no IsDeleted, no update columns, no RowVersion
-- TRIGGER: lines must balance against the header totals at commit; SQL Server has no deferred constraints, so the posting procedure checks it and a trigger rejects an unbalanced insert
CREATE TABLE dbo.JournalEntry (
    Id                     BIGINT        NOT NULL IDENTITY(1,1),
    EntryNumber            NVARCHAR(30)  NOT NULL,
    EntryDate              DATE          NOT NULL,
    FiscalPeriodId         BIGINT        NOT NULL,  -- Cannot post into a closed period
    EventTypeId            BIGINT        NOT NULL,  -- Posting event
    PostingRuleId          BIGINT        NULL,
    SourceDocumentTypeId   BIGINT        NOT NULL,
    SourceRecordId         BIGINT        NOT NULL,  -- Polymorphic: no FK
    FactoryId              BIGINT        NULL,      -- From the source document; profit by factory
    Description            NVARCHAR(300) NULL,
    CurrencyId             BIGINT        NOT NULL,  -- Currency of the source document
    ExchangeRate           DECIMAL(18,8) NOT NULL,
    TotalDebitBase         DECIMAL(18,2) NOT NULL,
    TotalCreditBase        DECIMAL(18,2) NOT NULL,  -- Must equal TotalDebitBase
    ReversesJournalEntryId BIGINT        NULL,      -- Set on a reversing entry
    IsSimulated            BIT           NOT NULL CONSTRAINT DF_JournalEntry_IsSimulated DEFAULT 0,
    CreatedAt              DATETIME2(3)  NOT NULL CONSTRAINT DF_JournalEntry_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT        NOT NULL,  -- System events use the system account (Id = 1)

    CONSTRAINT PK_JournalEntry PRIMARY KEY (Id),
    CONSTRAINT CK_JournalEntry_Balanced CHECK (TotalDebitBase = TotalCreditBase),
    CONSTRAINT CK_JournalEntry_ReversesJournalEntryId CHECK (ReversesJournalEntryId IS NULL OR ReversesJournalEntryId <> Id),
    CONSTRAINT FK_JournalEntry_FiscalPeriodId FOREIGN KEY (FiscalPeriodId) REFERENCES dbo.FiscalPeriod(Id),
    CONSTRAINT FK_JournalEntry_EventTypeId FOREIGN KEY (EventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_JournalEntry_PostingRuleId FOREIGN KEY (PostingRuleId) REFERENCES dbo.PostingRule(Id),
    CONSTRAINT FK_JournalEntry_SourceDocumentTypeId FOREIGN KEY (SourceDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_JournalEntry_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_JournalEntry_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_JournalEntry_ReversesJournalEntryId FOREIGN KEY (ReversesJournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_JournalEntry_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_JournalEntry_Number
    ON dbo.JournalEntry (EntryNumber);

-- One reversal per entry
CREATE UNIQUE INDEX UX_JournalEntry_Reversal
    ON dbo.JournalEntry (ReversesJournalEntryId)
    WHERE ReversesJournalEntryId IS NOT NULL;

CREATE INDEX IX_JournalEntry_Source
    ON dbo.JournalEntry (SourceDocumentTypeId, SourceRecordId);

CREATE INDEX IX_JournalEntry_Period
    ON dbo.JournalEntry (FiscalPeriodId, EntryDate);

CREATE INDEX IX_JournalEntry_Factory
    ON dbo.JournalEntry (FactoryId, EntryDate);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_JournalEntry_PostingRule ON dbo.JournalEntry (PostingRuleId) WHERE PostingRuleId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_JournalEntry_ReversesJournalEntry ON dbo.JournalEntry (ReversesJournalEntryId) WHERE ReversesJournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_JournalEntry_EventType ON dbo.JournalEntry (EventTypeId);
CREATE NONCLUSTERED INDEX IX_JournalEntry_Currency ON dbo.JournalEntry (CurrencyId);
GO
