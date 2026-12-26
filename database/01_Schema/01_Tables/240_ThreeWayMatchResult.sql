SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ThreeWayMatchResult (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    SupplierInvoiceId     BIGINT        NOT NULL,
    SupplierInvoiceLineId BIGINT        NOT NULL,
    PurchaseOrderLineId   BIGINT        NOT NULL,
    GoodsReceiptLineId    BIGINT        NULL,
    OrderedQuantity       DECIMAL(18,3) NOT NULL,
    ReceivedQuantity      DECIMAL(18,3) NOT NULL,
    InvoicedQuantity      DECIMAL(18,3) NOT NULL,
    OrderedUnitPrice      DECIMAL(18,4) NOT NULL,
    InvoicedUnitPrice     DECIMAL(18,4) NOT NULL,
    QuantityVariance      AS (InvoicedQuantity - ReceivedQuantity) PERSISTED,
    PriceVariance         AS (InvoicedUnitPrice - OrderedUnitPrice) PERSISTED,
    Result                NVARCHAR(8)   NOT NULL,  -- Tolerances come from BusinessLimit
    MatchedAt             DATETIME2(3)  NOT NULL,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_ThreeWayMatchResult_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,

    CONSTRAINT PK_ThreeWayMatchResult PRIMARY KEY (Id),
    CONSTRAINT CK_ThreeWayMatchResult_Result CHECK (Result IN ('Matched','Mismatch')),
    CONSTRAINT FK_ThreeWayMatchResult_SupplierInvoiceId FOREIGN KEY (SupplierInvoiceId) REFERENCES dbo.SupplierInvoice(Id),
    CONSTRAINT FK_ThreeWayMatchResult_SupplierInvoiceLineId FOREIGN KEY (SupplierInvoiceLineId) REFERENCES dbo.SupplierInvoiceLine(Id),
    CONSTRAINT FK_ThreeWayMatchResult_PurchaseOrderLineId FOREIGN KEY (PurchaseOrderLineId) REFERENCES dbo.PurchaseOrderLine(Id),
    CONSTRAINT FK_ThreeWayMatchResult_GoodsReceiptLineId FOREIGN KEY (GoodsReceiptLineId) REFERENCES dbo.GoodsReceiptLine(Id),
    CONSTRAINT FK_ThreeWayMatchResult_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_ThreeWayMatch
    ON dbo.ThreeWayMatchResult (SupplierInvoiceId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ThreeWayMatchResult_SupplierInvoiceLine ON dbo.ThreeWayMatchResult (SupplierInvoiceLineId);
CREATE NONCLUSTERED INDEX IX_ThreeWayMatchResult_PurchaseOrderLine ON dbo.ThreeWayMatchResult (PurchaseOrderLineId);
CREATE NONCLUSTERED INDEX IX_ThreeWayMatchResult_GoodsReceiptLine ON dbo.ThreeWayMatchResult (GoodsReceiptLineId) WHERE GoodsReceiptLineId IS NOT NULL;
GO
