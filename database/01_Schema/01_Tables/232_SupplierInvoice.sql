SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_SupplierInvoice_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Entered, OnHold, Matched, Posted, PartiallyPaid, Paid, Cancelled
-- TRIGGER: the status cannot move to Posted unless the latest ThreeWayMatchResult rows for all its lines are Matched
CREATE TABLE dbo.SupplierInvoice (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    SupplierInvoiceNumber NVARCHAR(30)  NOT NULL,  -- Internal number
    SupplierReference     NVARCHAR(60)  NOT NULL,  -- Number on the supplier's document
    DocumentKind          NVARCHAR(10)  NOT NULL,
    SupplierId            BIGINT        NOT NULL,
    PurchaseOrderId       BIGINT        NULL,
    SupplierReturnId      BIGINT        NULL,      -- Credit notes from a return
    OriginalInvoiceId     BIGINT        NULL,
    FactoryId             BIGINT        NOT NULL,
    InvoiceDate           DATE          NOT NULL,
    DueDate               DATE          NOT NULL,
    PaymentTermId         BIGINT        NOT NULL,
    CurrencyId            BIGINT        NOT NULL,  -- Document currency
    ExchangeRate          DECIMAL(18,8) NOT NULL,  -- Rate on the document date
    SubtotalAmount        DECIMAL(18,2) NOT NULL,
    TaxAmount             DECIMAL(18,2) NOT NULL,
    WithholdingTaxCodeId  BIGINT        NULL,
    WithholdingAmount     DECIMAL(18,2) NOT NULL,
    TotalAmount           DECIMAL(18,2) NOT NULL,  -- Document currency
    TotalAmountBase       DECIMAL(18,2) NOT NULL,
    OutstandingAmount     DECIMAL(18,2) NOT NULL,
    MatchedById           BIGINT        NULL,      -- Cannot approve this invoice's payment
    MatchedAt             DATETIME2(3)  NULL,
    JournalEntryId        BIGINT        NULL,
    StatusDocumentTypeId  BIGINT        NOT NULL,
    StatusId              BIGINT        NOT NULL,
    IsSimulated           BIT           NOT NULL CONSTRAINT DF_SupplierInvoice_IsSimulated DEFAULT 0,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_SupplierInvoice_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_SupplierInvoice_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_SupplierInvoice PRIMARY KEY (Id),
    CONSTRAINT CK_SupplierInvoice_Kind CHECK (
        DocumentKind IN ('Invoice','CreditNote')
        AND ((DocumentKind = 'CreditNote' AND OriginalInvoiceId IS NOT NULL) OR DocumentKind = 'Invoice')
        AND OutstandingAmount BETWEEN 0 AND TotalAmount),
    CONSTRAINT FK_SupplierInvoice_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_SupplierInvoice_PurchaseOrderId FOREIGN KEY (PurchaseOrderId) REFERENCES dbo.PurchaseOrder(Id),
    CONSTRAINT FK_SupplierInvoice_SupplierReturnId FOREIGN KEY (SupplierReturnId) REFERENCES dbo.SupplierReturn(Id),
    CONSTRAINT FK_SupplierInvoice_OriginalInvoiceId FOREIGN KEY (OriginalInvoiceId) REFERENCES dbo.SupplierInvoice(Id),
    CONSTRAINT FK_SupplierInvoice_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_SupplierInvoice_PaymentTermId FOREIGN KEY (PaymentTermId) REFERENCES dbo.PaymentTerm(Id),
    CONSTRAINT FK_SupplierInvoice_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_SupplierInvoice_WithholdingTaxCodeId FOREIGN KEY (WithholdingTaxCodeId) REFERENCES dbo.WithholdingTaxCode(Id),
    CONSTRAINT FK_SupplierInvoice_MatchedById FOREIGN KEY (MatchedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierInvoice_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_SupplierInvoice_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_SupplierInvoice_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_SupplierInvoice_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierInvoice_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierInvoice_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SupplierInvoice_Number
    ON dbo.SupplierInvoice (SupplierInvoiceNumber);

CREATE UNIQUE INDEX UX_SupplierInvoice_Reference
    ON dbo.SupplierInvoice (SupplierId, SupplierReference)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_PurchaseOrder ON dbo.SupplierInvoice (PurchaseOrderId) WHERE PurchaseOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_SupplierReturn ON dbo.SupplierInvoice (SupplierReturnId) WHERE SupplierReturnId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_OriginalInvoice ON dbo.SupplierInvoice (OriginalInvoiceId) WHERE OriginalInvoiceId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_Factory ON dbo.SupplierInvoice (FactoryId);
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_MatchedBy ON dbo.SupplierInvoice (MatchedById) WHERE MatchedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_JournalEntry ON dbo.SupplierInvoice (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_StatusDocumentTypeId_StatusId ON dbo.SupplierInvoice (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_InvoiceDate ON dbo.SupplierInvoice (InvoiceDate);
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_DueDate ON dbo.SupplierInvoice (DueDate);
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_SupplierId_InvoiceDate ON dbo.SupplierInvoice (SupplierId, InvoiceDate);
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_PaymentTerm ON dbo.SupplierInvoice (PaymentTermId);
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_Currency ON dbo.SupplierInvoice (CurrencyId);
CREATE NONCLUSTERED INDEX IX_SupplierInvoice_WithholdingTaxCode ON dbo.SupplierInvoice (WithholdingTaxCodeId) WHERE WithholdingTaxCodeId IS NOT NULL;
GO
