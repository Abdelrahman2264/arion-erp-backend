SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_GoodsReceipt_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Received, PartiallyReleased, Released, Cancelled
CREATE TABLE dbo.GoodsReceipt (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    ReceiptNumber        NVARCHAR(30)  NOT NULL,
    SupplierId           BIGINT        NOT NULL,
    PurchaseOrderId      BIGINT        NOT NULL,
    SupplierReturnId     BIGINT        NULL,  -- FK to SupplierReturn added later; set when the receipt is a replacement
    WarehouseId          BIGINT        NOT NULL,
    FactoryId            BIGINT        NOT NULL,
    ReceiptDate          DATE          NOT NULL,
    SupplierDeliveryNote NVARCHAR(50)  NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    Notes                NVARCHAR(500) NULL,
    PostedAt             DATETIME2(3)  NULL,
    PostedById           BIGINT        NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_GoodsReceipt_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_GoodsReceipt_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_GoodsReceipt_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_GoodsReceipt PRIMARY KEY (Id),
    CONSTRAINT FK_GoodsReceipt_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_GoodsReceipt_PurchaseOrderId FOREIGN KEY (PurchaseOrderId) REFERENCES dbo.PurchaseOrder(Id),
    CONSTRAINT FK_GoodsReceipt_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_GoodsReceipt_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_GoodsReceipt_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_GoodsReceipt_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_GoodsReceipt_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_GoodsReceipt_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_GoodsReceipt_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_GoodsReceipt_Number
    ON dbo.GoodsReceipt (ReceiptNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_GoodsReceipt_SupplierId_ReceiptDate ON dbo.GoodsReceipt (SupplierId, ReceiptDate);
CREATE NONCLUSTERED INDEX IX_GoodsReceipt_PurchaseOrder ON dbo.GoodsReceipt (PurchaseOrderId);
CREATE NONCLUSTERED INDEX IX_GoodsReceipt_Warehouse ON dbo.GoodsReceipt (WarehouseId);
CREATE NONCLUSTERED INDEX IX_GoodsReceipt_Factory ON dbo.GoodsReceipt (FactoryId);
CREATE NONCLUSTERED INDEX IX_GoodsReceipt_StatusDocumentTypeId_StatusId ON dbo.GoodsReceipt (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_GoodsReceipt_SupplierReturn ON dbo.GoodsReceipt (SupplierReturnId) WHERE SupplierReturnId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_GoodsReceipt_ReceiptDate ON dbo.GoodsReceipt (ReceiptDate);
GO
