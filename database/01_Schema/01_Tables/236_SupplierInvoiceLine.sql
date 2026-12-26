SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SupplierInvoiceLine (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    SupplierInvoiceId     BIGINT        NOT NULL,
    [LineNo]              INT           NOT NULL,  -- LineNo is a reserved word
    PurchaseOrderLineId   BIGINT        NULL,
    GoodsReceiptLineId    BIGINT        NULL,
    OriginalInvoiceLineId BIGINT        NULL,
    ItemId                BIGINT        NULL,
    Description           NVARCHAR(200) NOT NULL,
    Quantity              DECIMAL(18,3) NOT NULL,
    UnitPrice             DECIMAL(18,4) NOT NULL,  -- Supplier currency
    LineNetAmount         DECIMAL(18,2) NOT NULL,
    TaxCodeId             BIGINT        NOT NULL,
    TaxRatePercent        DECIMAL(9,4)  NOT NULL,
    TaxAmount             DECIMAL(18,2) NOT NULL,
    LineTotal             DECIMAL(18,2) NOT NULL,
    IsCapitalizable       BIT           NOT NULL,  -- Line becomes a fixed asset
    AssetCategoryId       BIGINT        NULL,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_SupplierInvoiceLine_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_SupplierInvoiceLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_SupplierInvoiceLine PRIMARY KEY (Id),
    CONSTRAINT CK_SupplierInvoiceLine_Capitalizable CHECK (IsCapitalizable = 0 OR AssetCategoryId IS NOT NULL),
    CONSTRAINT FK_SupplierInvoiceLine_SupplierInvoiceId FOREIGN KEY (SupplierInvoiceId) REFERENCES dbo.SupplierInvoice(Id),
    CONSTRAINT FK_SupplierInvoiceLine_PurchaseOrderLineId FOREIGN KEY (PurchaseOrderLineId) REFERENCES dbo.PurchaseOrderLine(Id),
    CONSTRAINT FK_SupplierInvoiceLine_GoodsReceiptLineId FOREIGN KEY (GoodsReceiptLineId) REFERENCES dbo.GoodsReceiptLine(Id),
    CONSTRAINT FK_SupplierInvoiceLine_OriginalInvoiceLineId FOREIGN KEY (OriginalInvoiceLineId) REFERENCES dbo.SupplierInvoiceLine(Id),
    CONSTRAINT FK_SupplierInvoiceLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_SupplierInvoiceLine_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_SupplierInvoiceLine_AssetCategoryId FOREIGN KEY (AssetCategoryId) REFERENCES dbo.AssetCategory(Id),
    CONSTRAINT FK_SupplierInvoiceLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierInvoiceLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierInvoiceLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SupplierInvoiceLine
    ON dbo.SupplierInvoiceLine (SupplierInvoiceId, [LineNo])
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierInvoiceLine_PurchaseOrderLine ON dbo.SupplierInvoiceLine (PurchaseOrderLineId) WHERE PurchaseOrderLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoiceLine_GoodsReceiptLine ON dbo.SupplierInvoiceLine (GoodsReceiptLineId) WHERE GoodsReceiptLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoiceLine_OriginalInvoiceLine ON dbo.SupplierInvoiceLine (OriginalInvoiceLineId) WHERE OriginalInvoiceLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoiceLine_Item ON dbo.SupplierInvoiceLine (ItemId) WHERE ItemId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoiceLine_AssetCategory ON dbo.SupplierInvoiceLine (AssetCategoryId) WHERE AssetCategoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierInvoiceLine_TaxCode ON dbo.SupplierInvoiceLine (TaxCodeId);
GO
