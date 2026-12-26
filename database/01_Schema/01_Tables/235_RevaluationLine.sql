SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.RevaluationLine (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    RevaluationRunId  BIGINT        NOT NULL,
    DocumentKind      NVARCHAR(15)  NOT NULL,
    SalesInvoiceId    BIGINT        NULL,
    SupplierInvoiceId BIGINT        NULL,
    CurrencyId        BIGINT        NOT NULL,
    OutstandingAmount DECIMAL(18,2) NOT NULL,
    OldRate           DECIMAL(18,8) NOT NULL,
    NewRate           DECIMAL(18,8) NOT NULL,
    DifferenceBase    DECIMAL(18,2) NOT NULL,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_RevaluationLine_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_RevaluationLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_RevaluationLine PRIMARY KEY (Id),
    CONSTRAINT CK_RevaluationLine CHECK (
        (DocumentKind = 'SalesInvoice' AND SalesInvoiceId IS NOT NULL AND SupplierInvoiceId IS NULL)
        OR (DocumentKind = 'SupplierInvoice' AND SupplierInvoiceId IS NOT NULL AND SalesInvoiceId IS NULL)),
    CONSTRAINT FK_RevaluationLine_RevaluationRunId FOREIGN KEY (RevaluationRunId) REFERENCES dbo.RevaluationRun(Id),
    CONSTRAINT FK_RevaluationLine_SalesInvoiceId FOREIGN KEY (SalesInvoiceId) REFERENCES dbo.SalesInvoice(Id),
    CONSTRAINT FK_RevaluationLine_SupplierInvoiceId FOREIGN KEY (SupplierInvoiceId) REFERENCES dbo.SupplierInvoice(Id),
    CONSTRAINT FK_RevaluationLine_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_RevaluationLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RevaluationLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RevaluationLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_RevaluationLine_RevaluationRun ON dbo.RevaluationLine (RevaluationRunId);
CREATE NONCLUSTERED INDEX IX_RevaluationLine_SalesInvoice ON dbo.RevaluationLine (SalesInvoiceId) WHERE SalesInvoiceId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RevaluationLine_SupplierInvoice ON dbo.RevaluationLine (SupplierInvoiceId) WHERE SupplierInvoiceId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RevaluationLine_Currency ON dbo.RevaluationLine (CurrencyId);
GO
