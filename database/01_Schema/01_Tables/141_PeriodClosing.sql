SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PeriodClosing_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: InProgress, ChecklistComplete, PendingApproval, Closed
-- TRIGGER: closing needs three StatementSignOff rows, an Approved BankReconciliation for every bank account, a Posted DepreciationRun, and a Posted RevaluationRun when revaluation is used
-- One per period
CREATE TABLE dbo.PeriodClosing (
    Id                        BIGINT       NOT NULL IDENTITY(1,1),
    FiscalPeriodId            BIGINT       NOT NULL,
    StatementsSignedOffAt     DATETIME2(3) NULL,
    ReconciliationsApprovedAt DATETIME2(3) NULL,
    DepreciationCompletedAt   DATETIME2(3) NULL,
    RevaluationCompletedAt    DATETIME2(3) NULL,  -- Only when revaluation is used
    ClosedAt                  DATETIME2(3) NULL,
    StatusDocumentTypeId      BIGINT       NOT NULL,
    StatusId                  BIGINT       NOT NULL,
    IsSimulated               BIT          NOT NULL CONSTRAINT DF_PeriodClosing_IsSimulated DEFAULT 0,
    IsDeleted                 BIT          NOT NULL CONSTRAINT DF_PeriodClosing_IsDeleted DEFAULT 0,
    CreatedAt                 DATETIME2(3) NOT NULL CONSTRAINT DF_PeriodClosing_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById               BIGINT       NOT NULL,
    UpdatedAt                 DATETIME2(3) NULL,
    UpdatedById               BIGINT       NULL,
    RowVersion                ROWVERSION   NOT NULL,
    DeletedAt                 DATETIME2(3) NULL,
    DeletedById               BIGINT       NULL,

    CONSTRAINT PK_PeriodClosing PRIMARY KEY (Id),
    CONSTRAINT FK_PeriodClosing_FiscalPeriodId FOREIGN KEY (FiscalPeriodId) REFERENCES dbo.FiscalPeriod(Id),
    CONSTRAINT FK_PeriodClosing_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PeriodClosing_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PeriodClosing_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PeriodClosing_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PeriodClosing_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PeriodClosing
    ON dbo.PeriodClosing (FiscalPeriodId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PeriodClosing_StatusDocumentTypeId_StatusId ON dbo.PeriodClosing (StatusDocumentTypeId, StatusId);
GO
