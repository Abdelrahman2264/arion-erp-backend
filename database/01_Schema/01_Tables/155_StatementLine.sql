SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StatementLine (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    BankStatementId BIGINT        NOT NULL,
    [LineNo]        INT           NOT NULL,  -- LineNo is a reserved word
    TransactionDate DATE          NOT NULL,
    ValueDate       DATE          NULL,
    Description     NVARCHAR(300) NULL,
    Reference       NVARCHAR(100) NULL,
    Amount          DECIMAL(18,2) NOT NULL,  -- Signed: deposits positive, withdrawals negative
    Balance         DECIMAL(18,2) NULL,
    MatchStatus     NVARCHAR(16)  NOT NULL,
    JournalEntryId  BIGINT        NULL,      -- Set when a charge, interest or unidentified item is auto-posted
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_StatementLine_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_StatementLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_StatementLine PRIMARY KEY (Id),
    CONSTRAINT CK_StatementLine_MatchStatus CHECK (MatchStatus IN ('Unmatched','PartiallyMatched','Matched','AutoPosted')),
    CONSTRAINT FK_StatementLine_BankStatementId FOREIGN KEY (BankStatementId) REFERENCES dbo.BankStatement(Id),
    CONSTRAINT FK_StatementLine_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_StatementLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StatementLine
    ON dbo.StatementLine (BankStatementId, [LineNo])
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StatementLine_JournalEntry ON dbo.StatementLine (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StatementLine_Reference ON dbo.StatementLine (Reference);
GO
