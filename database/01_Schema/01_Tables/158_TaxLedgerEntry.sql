SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: no IsDeleted, no update columns, no RowVersion
CREATE TABLE dbo.TaxLedgerEntry (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    SourceDocumentTypeId BIGINT        NOT NULL,
    SourceRecordId       BIGINT        NOT NULL,  -- Polymorphic: no FK
    SourceLineRecordId   BIGINT        NULL,
    TaxCodeId            BIGINT        NOT NULL,
    TaxRatePercent       DECIMAL(9,4)  NOT NULL,
    Direction            NVARCHAR(6)   NOT NULL,
    TaxableAmountBase    DECIMAL(18,2) NOT NULL,  -- Signed; negative for credit notes
    TaxAmountBase        DECIMAL(18,2) NOT NULL,
    EntryDate            DATE          NOT NULL,
    FiscalPeriodId       BIGINT        NOT NULL,
    FactoryId            BIGINT        NULL,
    JournalEntryId       BIGINT        NULL,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_TaxLedgerEntry_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,

    CONSTRAINT PK_TaxLedgerEntry PRIMARY KEY (Id),
    CONSTRAINT CK_TaxLedgerEntry_Direction CHECK (Direction IN ('Output','Input')),
    CONSTRAINT FK_TaxLedgerEntry_SourceDocumentTypeId FOREIGN KEY (SourceDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_TaxLedgerEntry_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_TaxLedgerEntry_FiscalPeriodId FOREIGN KEY (FiscalPeriodId) REFERENCES dbo.FiscalPeriod(Id),
    CONSTRAINT FK_TaxLedgerEntry_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_TaxLedgerEntry_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_TaxLedgerEntry_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_TaxLedger
    ON dbo.TaxLedgerEntry (TaxCodeId, FiscalPeriodId);

CREATE INDEX IX_TaxLedger_Source
    ON dbo.TaxLedgerEntry (SourceDocumentTypeId, SourceRecordId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TaxLedgerEntry_FiscalPeriod ON dbo.TaxLedgerEntry (FiscalPeriodId);
CREATE NONCLUSTERED INDEX IX_TaxLedgerEntry_Factory ON dbo.TaxLedgerEntry (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TaxLedgerEntry_JournalEntry ON dbo.TaxLedgerEntry (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TaxLedgerEntry_EntryDate ON dbo.TaxLedgerEntry (EntryDate);
GO
