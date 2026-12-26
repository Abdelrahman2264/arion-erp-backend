SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_BankReconciliation_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Prepared, Approved, Rejected
-- TRIGGER: the status cannot become Prepared unless DifferenceAmount = 0
-- TRIGGER: the approver must differ from the preparer and from everyone who released a payment on this account in the period
CREATE TABLE dbo.BankReconciliation (
    Id                       BIGINT        NOT NULL IDENTITY(1,1),
    BankAccountId            BIGINT        NOT NULL,
    FiscalPeriodId           BIGINT        NOT NULL,
    BookBalance              DECIMAL(18,2) NOT NULL,
    StatementBalance         DECIMAL(18,2) NOT NULL,
    OutstandingPaymentsTotal DECIMAL(18,2) NOT NULL,
    DepositsInTransitTotal   DECIMAL(18,2) NOT NULL,
    DifferenceAmount         AS (StatementBalance + DepositsInTransitTotal - OutstandingPaymentsTotal - BookBalance),
    ApprovedById             BIGINT        NULL,  -- Finance manager
    ApprovedAt               DATETIME2(3)  NULL,
    StatusDocumentTypeId     BIGINT        NOT NULL,
    StatusId                 BIGINT        NOT NULL,
    IsSimulated              BIT           NOT NULL CONSTRAINT DF_BankReconciliation_IsSimulated DEFAULT 0,
    IsDeleted                BIT           NOT NULL CONSTRAINT DF_BankReconciliation_IsDeleted DEFAULT 0,
    CreatedAt                DATETIME2(3)  NOT NULL CONSTRAINT DF_BankReconciliation_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById              BIGINT        NOT NULL,
    UpdatedAt                DATETIME2(3)  NULL,
    UpdatedById              BIGINT        NULL,
    RowVersion               ROWVERSION    NOT NULL,
    DeletedAt                DATETIME2(3)  NULL,
    DeletedById              BIGINT        NULL,

    CONSTRAINT PK_BankReconciliation PRIMARY KEY (Id),
    CONSTRAINT FK_BankReconciliation_BankAccountId FOREIGN KEY (BankAccountId) REFERENCES dbo.BankAccount(Id),
    CONSTRAINT FK_BankReconciliation_FiscalPeriodId FOREIGN KEY (FiscalPeriodId) REFERENCES dbo.FiscalPeriod(Id),
    CONSTRAINT FK_BankReconciliation_ApprovedById FOREIGN KEY (ApprovedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BankReconciliation_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_BankReconciliation_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_BankReconciliation_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BankReconciliation_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BankReconciliation_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_BankReconciliation
    ON dbo.BankReconciliation (BankAccountId, FiscalPeriodId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_BankReconciliation_FiscalPeriod ON dbo.BankReconciliation (FiscalPeriodId);
CREATE NONCLUSTERED INDEX IX_BankReconciliation_ApprovedBy ON dbo.BankReconciliation (ApprovedById) WHERE ApprovedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_BankReconciliation_StatusDocumentTypeId_StatusId ON dbo.BankReconciliation (StatusDocumentTypeId, StatusId);
GO
