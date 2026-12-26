SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: ReceivedQuantity may exceed Quantity only within the over-receipt tolerance held in BusinessLimit
CREATE TABLE dbo.PurchaseOrderLine (
    Id                        BIGINT        NOT NULL IDENTITY(1,1),
    PurchaseOrderId           BIGINT        NOT NULL,
    [LineNo]                  INT           NOT NULL,  -- LineNo is a reserved word
    PurchaseRequisitionLineId BIGINT        NULL,      -- FK to PurchaseRequisitionLine added later
    ItemId                    BIGINT        NOT NULL,
    Quantity                  DECIMAL(18,3) NOT NULL,
    UnitOfMeasureId           BIGINT        NOT NULL,
    UnitPrice                 DECIMAL(18,4) NOT NULL,  -- Supplier currency
    TaxCodeId                 BIGINT        NOT NULL,
    TaxRatePercent            DECIMAL(9,4)  NOT NULL,
    LineNetAmount             DECIMAL(18,2) NOT NULL,
    TaxAmount                 DECIMAL(18,2) NOT NULL,
    LineTotal                 DECIMAL(18,2) NOT NULL,
    ReceivedQuantity          DECIMAL(18,3) NOT NULL,  -- Maintained by goods receipts
    InvoicedQuantity          DECIMAL(18,3) NOT NULL,  -- Maintained by supplier invoices
    ExpectedDeliveryDate      DATE          NULL,
    IsDeleted                 BIT           NOT NULL CONSTRAINT DF_PurchaseOrderLine_IsDeleted DEFAULT 0,
    CreatedAt                 DATETIME2(3)  NOT NULL CONSTRAINT DF_PurchaseOrderLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById               BIGINT        NOT NULL,
    UpdatedAt                 DATETIME2(3)  NULL,
    UpdatedById               BIGINT        NULL,
    RowVersion                ROWVERSION    NOT NULL,
    DeletedAt                 DATETIME2(3)  NULL,
    DeletedById               BIGINT        NULL,

    CONSTRAINT PK_PurchaseOrderLine PRIMARY KEY (Id),
    CONSTRAINT CK_PurchaseOrderLine_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_PurchaseOrderLine_ReceivedQuantity CHECK (ReceivedQuantity >= 0),
    CONSTRAINT CK_PurchaseOrderLine_InvoicedQuantity CHECK (InvoicedQuantity >= 0),
    CONSTRAINT FK_PurchaseOrderLine_PurchaseOrderId FOREIGN KEY (PurchaseOrderId) REFERENCES dbo.PurchaseOrder(Id),
    CONSTRAINT FK_PurchaseOrderLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_PurchaseOrderLine_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_PurchaseOrderLine_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_PurchaseOrderLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseOrderLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseOrderLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PurchaseOrderLine
    ON dbo.PurchaseOrderLine (PurchaseOrderId, [LineNo])
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PurchaseOrderLine_Item ON dbo.PurchaseOrderLine (ItemId);
CREATE NONCLUSTERED INDEX IX_PurchaseOrderLine_PurchaseRequisitionLine ON dbo.PurchaseOrderLine (PurchaseRequisitionLineId) WHERE PurchaseRequisitionLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseOrderLine_UnitOfMeasure ON dbo.PurchaseOrderLine (UnitOfMeasureId);
CREATE NONCLUSTERED INDEX IX_PurchaseOrderLine_TaxCode ON dbo.PurchaseOrderLine (TaxCodeId);
GO
