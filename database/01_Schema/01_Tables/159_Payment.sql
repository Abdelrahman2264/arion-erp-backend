SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Payment_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Prepared, PendingApproval, Approved, Rejected, Posted, Cancelled
-- TRIGGER: payments above the supplier-payment limit in BusinessLimit need Finance Manager approval
-- TRIGGER: ReleasedById must differ from the preparer and from whoever entered or matched the invoice
CREATE TABLE dbo.Payment (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    PaymentNumber        NVARCHAR(30)  NOT NULL,
    Direction            NVARCHAR(3)   NOT NULL,
    Purpose              NVARCHAR(16)  NOT NULL,
    CustomerCompanyId    BIGINT        NULL,
    SupplierId           BIGINT        NULL,
    PayrollRunId         BIGINT        NULL,      -- One salary payment per run
    PaymentDate          DATE          NOT NULL,
    BankAccountId        BIGINT        NOT NULL,
    FactoryId            BIGINT        NULL,
    CurrencyId           BIGINT        NOT NULL,  -- Document currency
    ExchangeRate         DECIMAL(18,8) NOT NULL,  -- Rate on the document date
    Amount               DECIMAL(18,2) NOT NULL,  -- Document currency
    AmountBase           DECIMAL(18,2) NOT NULL,  -- Base currency
    WithholdingTaxCodeId BIGINT        NULL,
    WithholdingAmount    DECIMAL(18,2) NOT NULL,
    PaymentMethod        NVARCHAR(12)  NOT NULL,
    Reference            NVARCHAR(100) NULL,
    ReleasedById         BIGINT        NULL,      -- Releaser; cannot approve that period's bank reconciliation
    ReleasedAt           DATETIME2(3)  NULL,
    JournalEntryId       BIGINT        NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    Notes                NVARCHAR(500) NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_Payment_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_Payment_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_Payment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_Payment PRIMARY KEY (Id),
    CONSTRAINT CK_Payment_Direction CHECK (Direction IN ('In','Out')),
    CONSTRAINT CK_Payment_PaymentMethod CHECK (PaymentMethod IN ('BankTransfer','Cheque','Cash','Simulated')),
    CONSTRAINT CK_Payment_Purpose CHECK (
           (Purpose = 'CustomerReceipt' AND Direction = 'In' AND CustomerCompanyId IS NOT NULL)
        OR (Purpose = 'CustomerRefund' AND Direction = 'Out' AND CustomerCompanyId IS NOT NULL)
        OR (Purpose = 'SupplierPayment' AND Direction = 'Out' AND SupplierId IS NOT NULL)
        OR (Purpose = 'SalaryPayment' AND Direction = 'Out' AND PayrollRunId IS NOT NULL)),
    CONSTRAINT CK_Payment_Amount CHECK (Amount > 0),
    CONSTRAINT FK_Payment_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_Payment_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_Payment_PayrollRunId FOREIGN KEY (PayrollRunId) REFERENCES dbo.PayrollRun(Id),
    CONSTRAINT FK_Payment_BankAccountId FOREIGN KEY (BankAccountId) REFERENCES dbo.BankAccount(Id),
    CONSTRAINT FK_Payment_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Payment_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_Payment_WithholdingTaxCodeId FOREIGN KEY (WithholdingTaxCodeId) REFERENCES dbo.WithholdingTaxCode(Id),
    CONSTRAINT FK_Payment_ReleasedById FOREIGN KEY (ReleasedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Payment_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_Payment_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Payment_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Payment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Payment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Payment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Payment_Number
    ON dbo.Payment (PaymentNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Payment_CustomerCompanyId_PaymentDate ON dbo.Payment (CustomerCompanyId, PaymentDate);
CREATE NONCLUSTERED INDEX IX_Payment_SupplierId_PaymentDate ON dbo.Payment (SupplierId, PaymentDate);
CREATE NONCLUSTERED INDEX IX_Payment_PayrollRun ON dbo.Payment (PayrollRunId) WHERE PayrollRunId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Payment_BankAccount ON dbo.Payment (BankAccountId);
CREATE NONCLUSTERED INDEX IX_Payment_Factory ON dbo.Payment (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Payment_ReleasedBy ON dbo.Payment (ReleasedById) WHERE ReleasedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Payment_JournalEntry ON dbo.Payment (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Payment_StatusDocumentTypeId_StatusId ON dbo.Payment (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_Payment_Reference ON dbo.Payment (Reference);
CREATE NONCLUSTERED INDEX IX_Payment_PaymentDate ON dbo.Payment (PaymentDate);
CREATE NONCLUSTERED INDEX IX_Payment_Currency ON dbo.Payment (CurrencyId);
CREATE NONCLUSTERED INDEX IX_Payment_WithholdingTaxCode ON dbo.Payment (WithholdingTaxCodeId) WHERE WithholdingTaxCodeId IS NOT NULL;
GO
