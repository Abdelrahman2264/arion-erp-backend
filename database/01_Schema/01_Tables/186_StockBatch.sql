SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: a finished-goods StockBatch has the same BatchNumber as its ProductionBatch
-- Both tables draw numbers from the same NumberSequence document type (BatchNumber)
CREATE TABLE dbo.StockBatch (
    Id                 BIGINT       NOT NULL IDENTITY(1,1),
    ItemId             BIGINT       NOT NULL,
    BatchNumber        NVARCHAR(50) NOT NULL,  -- Barcode value, globally UNIQUE
    OriginType         NVARCHAR(15) NOT NULL,
    GoodsReceiptLineId BIGINT       NULL,      -- FK to GoodsReceiptLine added later
    ProductionBatchId  BIGINT       NULL,
    SupplierId         BIGINT       NULL,
    SupplierLotNumber  NVARCHAR(50) NULL,
    ReceivedDate       DATE         NOT NULL,
    IsDeleted          BIT          NOT NULL CONSTRAINT DF_StockBatch_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3) NOT NULL CONSTRAINT DF_StockBatch_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT       NOT NULL,
    UpdatedAt          DATETIME2(3) NULL,
    UpdatedById        BIGINT       NULL,
    RowVersion         ROWVERSION   NOT NULL,
    DeletedAt          DATETIME2(3) NULL,
    DeletedById        BIGINT       NULL,

    CONSTRAINT PK_StockBatch PRIMARY KEY (Id),
    CONSTRAINT CK_StockBatch_BatchNumber CHECK (BatchNumber NOT LIKE '%[^A-Z0-9-]%'),
    CONSTRAINT CK_StockBatch_OriginType CHECK (OriginType IN ('GoodsReceipt','Production','CustomerReturn','Adjustment')),
    CONSTRAINT FK_StockBatch_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_StockBatch_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_StockBatch_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_StockBatch_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockBatch_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockBatch_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StockBatch
    ON dbo.StockBatch (BatchNumber)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockBatch_ItemId_ReceivedDate ON dbo.StockBatch (ItemId, ReceivedDate);
CREATE NONCLUSTERED INDEX IX_StockBatch_ProductionBatch ON dbo.StockBatch (ProductionBatchId) WHERE ProductionBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockBatch_Supplier ON dbo.StockBatch (SupplierId) WHERE SupplierId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockBatch_GoodsReceiptLine ON dbo.StockBatch (GoodsReceiptLineId) WHERE GoodsReceiptLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockBatch_SupplierLotNumber ON dbo.StockBatch (SupplierLotNumber);
GO
