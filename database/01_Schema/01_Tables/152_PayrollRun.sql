SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PayrollRun_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Prepared, Approved, Posted, Paid, Cancelled
-- TRIGGER: at most one non-Cancelled original run (ReversesPayrollRunId IS NULL) per PayrollMonth; posting is refused in a closed month
CREATE TABLE dbo.PayrollRun (
    Id                         BIGINT        NOT NULL IDENTITY(1,1),
    RunNumber                  NVARCHAR(30)  NOT NULL,
    PayrollMonth               DATE          NOT NULL,  -- First day of the month
    FiscalPeriodId             BIGINT        NOT NULL,
    PayrollRuleSetId           BIGINT        NOT NULL,  -- Rule set in force when calculated
    ReversesPayrollRunId       BIGINT        NULL,      -- A posted run is corrected only by reversal
    EmployeeCount              INT           NOT NULL,
    TotalGrossBase             DECIMAL(18,2) NOT NULL,
    TotalDeductionsBase        DECIMAL(18,2) NOT NULL,
    TotalIncomeTaxBase         DECIMAL(18,2) NOT NULL,
    TotalEmployeeInsuranceBase DECIMAL(18,2) NOT NULL,
    TotalEmployerInsuranceBase DECIMAL(18,2) NOT NULL,
    TotalNetBase               DECIMAL(18,2) NOT NULL,
    PostedAt                   DATETIME2(3)  NULL,
    JournalEntryId             BIGINT        NULL,
    StatusDocumentTypeId       BIGINT        NOT NULL,
    StatusId                   BIGINT        NOT NULL,
    Notes                      NVARCHAR(500) NULL,
    IsSimulated                BIT           NOT NULL CONSTRAINT DF_PayrollRun_IsSimulated DEFAULT 0,
    IsDeleted                  BIT           NOT NULL CONSTRAINT DF_PayrollRun_IsDeleted DEFAULT 0,
    CreatedAt                  DATETIME2(3)  NOT NULL CONSTRAINT DF_PayrollRun_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                BIGINT        NOT NULL,
    UpdatedAt                  DATETIME2(3)  NULL,
    UpdatedById                BIGINT        NULL,
    RowVersion                 ROWVERSION    NOT NULL,
    DeletedAt                  DATETIME2(3)  NULL,
    DeletedById                BIGINT        NULL,

    CONSTRAINT PK_PayrollRun PRIMARY KEY (Id),
    CONSTRAINT FK_PayrollRun_FiscalPeriodId FOREIGN KEY (FiscalPeriodId) REFERENCES dbo.FiscalPeriod(Id),
    CONSTRAINT FK_PayrollRun_PayrollRuleSetId FOREIGN KEY (PayrollRuleSetId) REFERENCES dbo.PayrollRuleSet(Id),
    CONSTRAINT FK_PayrollRun_ReversesPayrollRunId FOREIGN KEY (ReversesPayrollRunId) REFERENCES dbo.PayrollRun(Id),
    CONSTRAINT FK_PayrollRun_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_PayrollRun_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PayrollRun_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PayrollRun_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollRun_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollRun_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PayrollRun_Number
    ON dbo.PayrollRun (RunNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PayrollRun_FiscalPeriod ON dbo.PayrollRun (FiscalPeriodId);
CREATE NONCLUSTERED INDEX IX_PayrollRun_PayrollRuleSet ON dbo.PayrollRun (PayrollRuleSetId);
CREATE NONCLUSTERED INDEX IX_PayrollRun_ReversesPayrollRun ON dbo.PayrollRun (ReversesPayrollRunId) WHERE ReversesPayrollRunId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PayrollRun_JournalEntry ON dbo.PayrollRun (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PayrollRun_StatusDocumentTypeId_StatusId ON dbo.PayrollRun (StatusDocumentTypeId, StatusId);
GO
