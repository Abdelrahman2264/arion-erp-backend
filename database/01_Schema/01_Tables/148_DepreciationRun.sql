SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_DepreciationRun_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Posted, Reversed
-- TRIGGER: at most one non-Reversed run per FiscalPeriodId (the test depends on status, so no unique index)
-- Posted depreciation is corrected only by reversal
CREATE TABLE dbo.DepreciationRun (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    FiscalPeriodId        BIGINT        NOT NULL,
    RunDate               DATE          NOT NULL,
    TotalDepreciationBase DECIMAL(18,2) NOT NULL,
    JournalEntryId        BIGINT        NULL,
    StatusDocumentTypeId  BIGINT        NOT NULL,
    StatusId              BIGINT        NOT NULL,
    IsSimulated           BIT           NOT NULL CONSTRAINT DF_DepreciationRun_IsSimulated DEFAULT 0,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_DepreciationRun_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_DepreciationRun_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_DepreciationRun PRIMARY KEY (Id),
    CONSTRAINT FK_DepreciationRun_FiscalPeriodId FOREIGN KEY (FiscalPeriodId) REFERENCES dbo.FiscalPeriod(Id),
    CONSTRAINT FK_DepreciationRun_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_DepreciationRun_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_DepreciationRun_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_DepreciationRun_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DepreciationRun_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DepreciationRun_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DepreciationRun_FiscalPeriod ON dbo.DepreciationRun (FiscalPeriodId);
CREATE NONCLUSTERED INDEX IX_DepreciationRun_JournalEntry ON dbo.DepreciationRun (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DepreciationRun_StatusDocumentTypeId_StatusId ON dbo.DepreciationRun (StatusDocumentTypeId, StatusId);
GO
