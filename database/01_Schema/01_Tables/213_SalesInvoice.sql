SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_SalesInvoice_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Issued, PartiallyPaid, Paid, Cancelled (FOR A CREDIT NOTE, Paid MEANS FULLY APPLIED OR REFUNDED)
-- TRIGGER OR APPLICATION RULE: no invoice is created for a SalesOrder whose OrderType = 'Replacement'
CREATE TABLE dbo.SalesInvoice (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    InvoiceNumber        NVARCHAR(30)  NOT NULL,
    DocumentKind         NVARCHAR(10)  NOT NULL,
    SalesOrderId         BIGINT        NULL,      -- Required for invoices
    OriginalInvoiceId    BIGINT        NULL,      -- Required for credit notes
    CustomerReturnId     BIGINT        NULL,
    CustomerCompanyId    BIGINT        NOT NULL,
    FactoryId            BIGINT        NOT NULL,  -- Copied from the order's production factory
    InvoiceDate          DATE          NOT NULL,
    DueDate              DATE          NOT NULL,
    PaymentTermId        BIGINT        NOT NULL,
    CurrencyId           BIGINT        NOT NULL,  -- Document currency
    ExchangeRate         DECIMAL(18,8) NOT NULL,  -- Rate on the document date
    PricesIncludeTax     BIT           NOT NULL,
    SubtotalAmount       DECIMAL(18,2) NOT NULL,
    DiscountAmount       DECIMAL(18,2) NOT NULL,
    TaxAmount            DECIMAL(18,2) NOT NULL,
    TotalAmount          DECIMAL(18,2) NOT NULL,  -- Document currency
    TotalAmountBase      DECIMAL(18,2) NOT NULL,  -- Base currency
    OutstandingAmount    DECIMAL(18,2) NOT NULL,  -- Maintained by settlements; overdue is derived from DueDate
    JournalEntryId       BIGINT        NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    Notes                NVARCHAR(500) NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_SalesInvoice_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_SalesInvoice_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_SalesInvoice_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_SalesInvoice PRIMARY KEY (Id),
    CONSTRAINT CK_SalesInvoice_DocumentKind CHECK (DocumentKind IN ('Invoice','CreditNote')),
    CONSTRAINT CK_SalesInvoice_Kind CHECK (
        ((DocumentKind = 'Invoice' AND SalesOrderId IS NOT NULL AND OriginalInvoiceId IS NULL)
          OR (DocumentKind = 'CreditNote' AND OriginalInvoiceId IS NOT NULL))
        AND OutstandingAmount BETWEEN 0 AND TotalAmount),
    CONSTRAINT FK_SalesInvoice_SalesOrderId FOREIGN KEY (SalesOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_SalesInvoice_OriginalInvoiceId FOREIGN KEY (OriginalInvoiceId) REFERENCES dbo.SalesInvoice(Id),
    CONSTRAINT FK_SalesInvoice_CustomerReturnId FOREIGN KEY (CustomerReturnId) REFERENCES dbo.CustomerReturn(Id),
    CONSTRAINT FK_SalesInvoice_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_SalesInvoice_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_SalesInvoice_PaymentTermId FOREIGN KEY (PaymentTermId) REFERENCES dbo.PaymentTerm(Id),
    CONSTRAINT FK_SalesInvoice_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_SalesInvoice_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_SalesInvoice_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_SalesInvoice_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_SalesInvoice_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesInvoice_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesInvoice_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SalesInvoice_Number
    ON dbo.SalesInvoice (InvoiceNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SalesInvoice_SalesOrder ON dbo.SalesInvoice (SalesOrderId) WHERE SalesOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesInvoice_OriginalInvoice ON dbo.SalesInvoice (OriginalInvoiceId) WHERE OriginalInvoiceId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesInvoice_CustomerReturn ON dbo.SalesInvoice (CustomerReturnId) WHERE CustomerReturnId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesInvoice_CustomerCompanyId_InvoiceDate ON dbo.SalesInvoice (CustomerCompanyId, InvoiceDate);
CREATE NONCLUSTERED INDEX IX_SalesInvoice_Factory ON dbo.SalesInvoice (FactoryId);
CREATE NONCLUSTERED INDEX IX_SalesInvoice_JournalEntry ON dbo.SalesInvoice (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesInvoice_StatusDocumentTypeId_StatusId ON dbo.SalesInvoice (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_SalesInvoice_InvoiceDate ON dbo.SalesInvoice (InvoiceDate);
CREATE NONCLUSTERED INDEX IX_SalesInvoice_DueDate ON dbo.SalesInvoice (DueDate);
CREATE NONCLUSTERED INDEX IX_SalesInvoice_PaymentTerm ON dbo.SalesInvoice (PaymentTermId);
CREATE NONCLUSTERED INDEX IX_SalesInvoice_Currency ON dbo.SalesInvoice (CurrencyId);
GO
