SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_RevaluationRun_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Posted, Reversed
CREATE TABLE dbo.RevaluationRun (
    Id                     BIGINT       NOT NULL IDENTITY(1,1),
    FiscalPeriodId         BIGINT       NOT NULL,
    RunDate                DATE         NOT NULL,
    JournalEntryId         BIGINT       NULL,
    ReversalJournalEntryId BIGINT       NULL,  -- Posted in the next period
    StatusDocumentTypeId   BIGINT       NOT NULL,
    StatusId               BIGINT       NOT NULL,
    IsSimulated            BIT          NOT NULL CONSTRAINT DF_RevaluationRun_IsSimulated DEFAULT 0,
    IsDeleted              BIT          NOT NULL CONSTRAINT DF_RevaluationRun_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3) NOT NULL CONSTRAINT DF_RevaluationRun_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT       NOT NULL,
    UpdatedAt              DATETIME2(3) NULL,
    UpdatedById            BIGINT       NULL,
    RowVersion             ROWVERSION   NOT NULL,
    DeletedAt              DATETIME2(3) NULL,
    DeletedById            BIGINT       NULL,

    CONSTRAINT PK_RevaluationRun PRIMARY KEY (Id),
    CONSTRAINT FK_RevaluationRun_FiscalPeriodId FOREIGN KEY (FiscalPeriodId) REFERENCES dbo.FiscalPeriod(Id),
    CONSTRAINT FK_RevaluationRun_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_RevaluationRun_ReversalJournalEntryId FOREIGN KEY (ReversalJournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_RevaluationRun_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_RevaluationRun_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_RevaluationRun_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RevaluationRun_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RevaluationRun_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_RevaluationRun_FiscalPeriod ON dbo.RevaluationRun (FiscalPeriodId);
CREATE NONCLUSTERED INDEX IX_RevaluationRun_JournalEntry ON dbo.RevaluationRun (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RevaluationRun_ReversalJournalEntry ON dbo.RevaluationRun (ReversalJournalEntryId) WHERE ReversalJournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RevaluationRun_StatusDocumentTypeId_StatusId ON dbo.RevaluationRun (StatusDocumentTypeId, StatusId);
GO
