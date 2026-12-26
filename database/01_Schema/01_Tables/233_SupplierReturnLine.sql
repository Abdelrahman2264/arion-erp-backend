SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SupplierReturnLine (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    SupplierReturnId   BIGINT        NOT NULL,
    GoodsReceiptLineId BIGINT        NOT NULL,
    ItemId             BIGINT        NOT NULL,
    StockBatchId       BIGINT        NULL,
    Quantity           DECIMAL(18,3) NOT NULL,
    UnitOfMeasureId    BIGINT        NOT NULL,
    StockMovementId    BIGINT        NULL,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_SupplierReturnLine_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_SupplierReturnLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_SupplierReturnLine PRIMARY KEY (Id),
    CONSTRAINT FK_SupplierReturnLine_SupplierReturnId FOREIGN KEY (SupplierReturnId) REFERENCES dbo.SupplierReturn(Id),
    CONSTRAINT FK_SupplierReturnLine_GoodsReceiptLineId FOREIGN KEY (GoodsReceiptLineId) REFERENCES dbo.GoodsReceiptLine(Id),
    CONSTRAINT FK_SupplierReturnLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_SupplierReturnLine_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_SupplierReturnLine_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_SupplierReturnLine_StockMovementId FOREIGN KEY (StockMovementId) REFERENCES dbo.StockMovement(Id),
    CONSTRAINT FK_SupplierReturnLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierReturnLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierReturnLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierReturnLine_SupplierReturn ON dbo.SupplierReturnLine (SupplierReturnId);
CREATE NONCLUSTERED INDEX IX_SupplierReturnLine_GoodsReceiptLine ON dbo.SupplierReturnLine (GoodsReceiptLineId);
CREATE NONCLUSTERED INDEX IX_SupplierReturnLine_Item ON dbo.SupplierReturnLine (ItemId);
CREATE NONCLUSTERED INDEX IX_SupplierReturnLine_StockBatch ON dbo.SupplierReturnLine (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierReturnLine_StockMovement ON dbo.SupplierReturnLine (StockMovementId) WHERE StockMovementId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierReturnLine_UnitOfMeasure ON dbo.SupplierReturnLine (UnitOfMeasureId);
GO
