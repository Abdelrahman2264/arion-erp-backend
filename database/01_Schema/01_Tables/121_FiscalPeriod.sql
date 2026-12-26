SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_FiscalPeriod_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, Closed, Reopened
-- TRIGGER: periods must not overlap; ReopenReason is required when the period is reopened
-- Periods are never deleted. Journal entries and other postings are only allowed in an open or reopened period
CREATE TABLE dbo.FiscalPeriod (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    Code                 NVARCHAR(10)  NOT NULL,  -- E.g. 2026-11
    Name                 NVARCHAR(60)  NOT NULL,
    FiscalYear           INT           NOT NULL,
    PeriodNo             TINYINT       NOT NULL,
    StartDate            DATE          NOT NULL,
    EndDate              DATE          NOT NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    ClosedAt             DATETIME2(3)  NULL,
    ClosedById           BIGINT        NULL,
    ReopenedAt           DATETIME2(3)  NULL,
    ReopenedById         BIGINT        NULL,
    ReopenReason         NVARCHAR(500) NULL,      -- Required on reopening
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_FiscalPeriod_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_FiscalPeriod_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_FiscalPeriod PRIMARY KEY (Id),
    CONSTRAINT CK_FiscalPeriod_EndDate CHECK (EndDate >= StartDate),
    CONSTRAINT FK_FiscalPeriod_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_FiscalPeriod_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_FiscalPeriod_ClosedById FOREIGN KEY (ClosedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FiscalPeriod_ReopenedById FOREIGN KEY (ReopenedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FiscalPeriod_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FiscalPeriod_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FiscalPeriod_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_FiscalPeriod
    ON dbo.FiscalPeriod (Code)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_FiscalPeriod_YearPeriod
    ON dbo.FiscalPeriod (FiscalYear, PeriodNo)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_FiscalPeriod_StatusDocumentTypeId_StatusId ON dbo.FiscalPeriod (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_FiscalPeriod_ClosedBy ON dbo.FiscalPeriod (ClosedById) WHERE ClosedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FiscalPeriod_ReopenedBy ON dbo.FiscalPeriod (ReopenedById) WHERE ReopenedById IS NOT NULL;
GO
