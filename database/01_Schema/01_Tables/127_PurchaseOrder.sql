SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PurchaseOrder_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Sent, SupplierRefused, SupplierConfirmed, PartiallyReceived, Received, InvoiceMatched, Paid, Closed, Returned, Cancelled
-- TRIGGER: supplier selection confirmation is required before the PO can be Sent, and SupplierSelectionConfirmedById must never be the creator
CREATE TABLE dbo.PurchaseOrder (
    Id                             BIGINT         NOT NULL IDENTITY(1,1),
    PoNumber                       NVARCHAR(30)   NOT NULL,
    SupplierId                     BIGINT         NOT NULL,
    PurchaseRequisitionId          BIGINT         NOT NULL,
    FactoryId                      BIGINT         NOT NULL,  -- Receiving factory
    WarehouseId                    BIGINT         NULL,
    OrderDate                      DATE           NOT NULL,
    ExpectedDeliveryDate           DATE           NOT NULL,
    CurrencyId                     BIGINT         NOT NULL,  -- Document currency
    ExchangeRate                   DECIMAL(18,8)  NOT NULL,  -- Rate on the document date
    PaymentTermId                  BIGINT         NOT NULL,
    SubtotalAmount                 DECIMAL(18,2)  NOT NULL,
    TaxAmount                      DECIMAL(18,2)  NOT NULL,
    TotalAmount                    DECIMAL(18,2)  NOT NULL,  -- Document currency
    TotalAmountBase                DECIMAL(18,2)  NOT NULL,  -- Base currency
    RevisionNo                     INT            NOT NULL,  -- History in PoRevision
    ReplacesPurchaseOrderId        BIGINT         NULL,
    SupplierSelectionConfirmedById BIGINT         NULL,      -- Purchasing manager
    SupplierSelectionConfirmedAt   DATETIME2(3)   NULL,
    SentAt                         DATETIME2(3)   NULL,
    SupplierConfirmedAt            DATETIME2(3)   NULL,
    StatusDocumentTypeId           BIGINT         NOT NULL,
    StatusId                       BIGINT         NOT NULL,
    CancelReasonId                 BIGINT         NULL,
    Notes                          NVARCHAR(1000) NULL,
    IsSimulated                    BIT            NOT NULL CONSTRAINT DF_PurchaseOrder_IsSimulated DEFAULT 0,
    IsDeleted                      BIT            NOT NULL CONSTRAINT DF_PurchaseOrder_IsDeleted DEFAULT 0,
    CreatedAt                      DATETIME2(3)   NOT NULL CONSTRAINT DF_PurchaseOrder_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                    BIGINT         NOT NULL,
    UpdatedAt                      DATETIME2(3)   NULL,
    UpdatedById                    BIGINT         NULL,
    RowVersion                     ROWVERSION     NOT NULL,
    DeletedAt                      DATETIME2(3)   NULL,
    DeletedById                    BIGINT         NULL,

    CONSTRAINT PK_PurchaseOrder PRIMARY KEY (Id),
    CONSTRAINT CK_PurchaseOrder_RevisionNo CHECK (RevisionNo >= 1),
    CONSTRAINT CK_PurchaseOrder_ReplacesPurchaseOrderId CHECK (ReplacesPurchaseOrderId IS NULL OR ReplacesPurchaseOrderId <> Id),
    CONSTRAINT CK_PurchaseOrder_ExpectedDeliveryDate CHECK (ExpectedDeliveryDate >= OrderDate),
    CONSTRAINT FK_PurchaseOrder_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_PurchaseOrder_PurchaseRequisitionId FOREIGN KEY (PurchaseRequisitionId) REFERENCES dbo.PurchaseRequisition(Id),
    CONSTRAINT FK_PurchaseOrder_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_PurchaseOrder_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_PurchaseOrder_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_PurchaseOrder_PaymentTermId FOREIGN KEY (PaymentTermId) REFERENCES dbo.PaymentTerm(Id),
    CONSTRAINT FK_PurchaseOrder_ReplacesPurchaseOrderId FOREIGN KEY (ReplacesPurchaseOrderId) REFERENCES dbo.PurchaseOrder(Id),
    CONSTRAINT FK_PurchaseOrder_SupplierSelectionConfirmedById FOREIGN KEY (SupplierSelectionConfirmedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseOrder_CancelReasonId FOREIGN KEY (CancelReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_PurchaseOrder_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PurchaseOrder_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PurchaseOrder_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseOrder_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseOrder_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PurchaseOrder_Number
    ON dbo.PurchaseOrder (PoNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_SupplierId_OrderDate ON dbo.PurchaseOrder (SupplierId, OrderDate);
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_PurchaseRequisition ON dbo.PurchaseOrder (PurchaseRequisitionId);
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_Factory ON dbo.PurchaseOrder (FactoryId);
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_Warehouse ON dbo.PurchaseOrder (WarehouseId) WHERE WarehouseId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_ReplacesPurchaseOrder ON dbo.PurchaseOrder (ReplacesPurchaseOrderId) WHERE ReplacesPurchaseOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_SupplierSelectionConfirmedBy ON dbo.PurchaseOrder (SupplierSelectionConfirmedById) WHERE SupplierSelectionConfirmedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_StatusDocumentTypeId_StatusId ON dbo.PurchaseOrder (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_OrderDate ON dbo.PurchaseOrder (OrderDate);
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_ExpectedDeliveryDate ON dbo.PurchaseOrder (ExpectedDeliveryDate);
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_Currency ON dbo.PurchaseOrder (CurrencyId);
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_PaymentTerm ON dbo.PurchaseOrder (PaymentTermId);
CREATE NONCLUSTERED INDEX IX_PurchaseOrder_CancelReason ON dbo.PurchaseOrder (CancelReasonId) WHERE CancelReasonId IS NOT NULL;
GO
