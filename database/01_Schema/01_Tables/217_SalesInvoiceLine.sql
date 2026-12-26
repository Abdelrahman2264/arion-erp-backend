SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER OR APPLICATION: on a credit note, OriginalInvoiceLineId is required and TaxCodeId and TaxRatePercent are copied from the original line
CREATE TABLE dbo.SalesInvoiceLine (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    SalesInvoiceId        BIGINT        NOT NULL,
    [LineNo]              INT           NOT NULL,  -- LineNo is a reserved word
    SalesOrderLineId      BIGINT        NULL,
    OriginalInvoiceLineId BIGINT        NULL,
    ProductModelId        BIGINT        NULL,
    Description           NVARCHAR(200) NOT NULL,
    Quantity              DECIMAL(18,3) NOT NULL,
    UnitPrice             DECIMAL(18,2) NOT NULL,
    DiscountPercent       DECIMAL(9,4)  NOT NULL,
    LineNetAmount         DECIMAL(18,2) NOT NULL,
    TaxCodeId             BIGINT        NOT NULL,
    TaxRatePercent        DECIMAL(9,4)  NOT NULL,
    TaxAmount             DECIMAL(18,2) NOT NULL,
    LineTotal             DECIMAL(18,2) NOT NULL,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_SalesInvoiceLine_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_SalesInvoiceLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_SalesInvoiceLine PRIMARY KEY (Id),
    CONSTRAINT FK_SalesInvoiceLine_SalesInvoiceId FOREIGN KEY (SalesInvoiceId) REFERENCES dbo.SalesInvoice(Id),
    CONSTRAINT FK_SalesInvoiceLine_SalesOrderLineId FOREIGN KEY (SalesOrderLineId) REFERENCES dbo.SalesOrderLine(Id),
    CONSTRAINT FK_SalesInvoiceLine_OriginalInvoiceLineId FOREIGN KEY (OriginalInvoiceLineId) REFERENCES dbo.SalesInvoiceLine(Id),
    CONSTRAINT FK_SalesInvoiceLine_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_SalesInvoiceLine_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_SalesInvoiceLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesInvoiceLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesInvoiceLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SalesInvoiceLine
    ON dbo.SalesInvoiceLine (SalesInvoiceId, [LineNo])
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SalesInvoiceLine_SalesOrderLine ON dbo.SalesInvoiceLine (SalesOrderLineId) WHERE SalesOrderLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesInvoiceLine_OriginalInvoiceLine ON dbo.SalesInvoiceLine (OriginalInvoiceLineId) WHERE OriginalInvoiceLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesInvoiceLine_ProductModel ON dbo.SalesInvoiceLine (ProductModelId) WHERE ProductModelId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesInvoiceLine_TaxCode ON dbo.SalesInvoiceLine (TaxCodeId);
GO
