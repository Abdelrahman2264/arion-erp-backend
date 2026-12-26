SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: no IsDeleted, no update columns, no RowVersion
-- Not filtered because there is no IsDeleted
CREATE TABLE dbo.JournalLine (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    JournalEntryId     BIGINT        NOT NULL,
    [LineNo]           INT           NOT NULL,  -- LineNo is a reserved word
    AccountId          BIGINT        NOT NULL,
    CostCenterId       BIGINT        NULL,
    DebitBase          DECIMAL(18,2) NOT NULL,
    CreditBase         DECIMAL(18,2) NOT NULL,
    OriginalAmount     DECIMAL(18,2) NOT NULL,
    OriginalCurrencyId BIGINT        NOT NULL,
    ExchangeRate       DECIMAL(18,8) NOT NULL,
    TaxCodeId          BIGINT        NULL,
    Description        NVARCHAR(300) NULL,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_JournalLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,

    CONSTRAINT PK_JournalLine PRIMARY KEY (Id),
    CONSTRAINT CK_JournalLine_Side CHECK ((DebitBase = 0 AND CreditBase > 0) OR (CreditBase = 0 AND DebitBase > 0)),
    CONSTRAINT FK_JournalLine_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_JournalLine_AccountId FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_JournalLine_CostCenterId FOREIGN KEY (CostCenterId) REFERENCES dbo.CostCenter(Id),
    CONSTRAINT FK_JournalLine_OriginalCurrencyId FOREIGN KEY (OriginalCurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_JournalLine_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_JournalLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_JournalLine
    ON dbo.JournalLine (JournalEntryId, [LineNo]);

CREATE INDEX IX_JournalLine_Account
    ON dbo.JournalLine (AccountId, JournalEntryId);

CREATE INDEX IX_JournalLine_CostCenter
    ON dbo.JournalLine (CostCenterId, JournalEntryId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_JournalLine_OriginalCurrency ON dbo.JournalLine (OriginalCurrencyId);
CREATE NONCLUSTERED INDEX IX_JournalLine_TaxCode ON dbo.JournalLine (TaxCodeId) WHERE TaxCodeId IS NOT NULL;
GO
