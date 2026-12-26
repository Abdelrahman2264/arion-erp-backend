SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.GoodsReceiptLine (
    Id                  BIGINT        NOT NULL IDENTITY(1,1),
    GoodsReceiptId      BIGINT        NOT NULL,
    PurchaseOrderLineId BIGINT        NOT NULL,
    ItemId              BIGINT        NOT NULL,
    UnitOfMeasureId     BIGINT        NOT NULL,
    ReceivedQuantity    DECIMAL(18,3) NOT NULL,
    StockBatchId        BIGINT        NOT NULL,
    StorageLocationId   BIGINT        NULL,
    AcceptedQuantity    DECIMAL(18,3) NOT NULL,  -- Set by incoming inspection
    RejectedQuantity    DECIMAL(18,3) NOT NULL,
    IsDeleted           BIT           NOT NULL CONSTRAINT DF_GoodsReceiptLine_IsDeleted DEFAULT 0,
    CreatedAt           DATETIME2(3)  NOT NULL CONSTRAINT DF_GoodsReceiptLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById         BIGINT        NOT NULL,
    UpdatedAt           DATETIME2(3)  NULL,
    UpdatedById         BIGINT        NULL,
    RowVersion          ROWVERSION    NOT NULL,
    DeletedAt           DATETIME2(3)  NULL,
    DeletedById         BIGINT        NULL,

    CONSTRAINT PK_GoodsReceiptLine PRIMARY KEY (Id),
    CONSTRAINT CK_GoodsReceiptLine CHECK (AcceptedQuantity + RejectedQuantity <= ReceivedQuantity),
    CONSTRAINT FK_GoodsReceiptLine_GoodsReceiptId FOREIGN KEY (GoodsReceiptId) REFERENCES dbo.GoodsReceipt(Id),
    CONSTRAINT FK_GoodsReceiptLine_PurchaseOrderLineId FOREIGN KEY (PurchaseOrderLineId) REFERENCES dbo.PurchaseOrderLine(Id),
    CONSTRAINT FK_GoodsReceiptLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_GoodsReceiptLine_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_GoodsReceiptLine_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_GoodsReceiptLine_StorageLocationId FOREIGN KEY (StorageLocationId) REFERENCES dbo.StorageLocation(Id),
    CONSTRAINT FK_GoodsReceiptLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_GoodsReceiptLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_GoodsReceiptLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_GoodsReceiptLine_GoodsReceipt ON dbo.GoodsReceiptLine (GoodsReceiptId);
CREATE NONCLUSTERED INDEX IX_GoodsReceiptLine_PurchaseOrderLine ON dbo.GoodsReceiptLine (PurchaseOrderLineId);
CREATE NONCLUSTERED INDEX IX_GoodsReceiptLine_Item ON dbo.GoodsReceiptLine (ItemId);
CREATE NONCLUSTERED INDEX IX_GoodsReceiptLine_StockBatch ON dbo.GoodsReceiptLine (StockBatchId);
CREATE NONCLUSTERED INDEX IX_GoodsReceiptLine_StorageLocation ON dbo.GoodsReceiptLine (StorageLocationId) WHERE StorageLocationId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_GoodsReceiptLine_UnitOfMeasure ON dbo.GoodsReceiptLine (UnitOfMeasureId);
GO
