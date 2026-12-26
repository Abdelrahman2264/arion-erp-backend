SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Not filtered: NULLs compare equal in SQL Server UNIQUE indexes, so there is one row per combination
-- The balance is updated under RowVersion together with its StockMovement in one transaction
CREATE TABLE dbo.StockBalance (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    ItemId            BIGINT        NOT NULL,
    WarehouseId       BIGINT        NOT NULL,
    StorageLocationId BIGINT        NULL,
    StockBatchId      BIGINT        NULL,  -- NULL for non-batch items
    StockStatusId     BIGINT        NOT NULL,
    Quantity          DECIMAL(18,3) NOT NULL,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_StockBalance_CreatedAt DEFAULT SYSUTCDATETIME(),
    UpdatedAt         DATETIME2(3)  NULL,
    RowVersion        ROWVERSION    NOT NULL,

    CONSTRAINT PK_StockBalance PRIMARY KEY (Id),
    CONSTRAINT CK_StockBalance_Quantity CHECK (Quantity >= 0),
    CONSTRAINT FK_StockBalance_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_StockBalance_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StockBalance_StorageLocationId FOREIGN KEY (StorageLocationId) REFERENCES dbo.StorageLocation(Id),
    CONSTRAINT FK_StockBalance_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_StockBalance_StockStatusId FOREIGN KEY (StockStatusId) REFERENCES dbo.StockStatus(Id)
);

CREATE UNIQUE INDEX UX_StockBalance
    ON dbo.StockBalance (ItemId, WarehouseId, StorageLocationId, StockBatchId, StockStatusId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockBalance_Warehouse ON dbo.StockBalance (WarehouseId);
CREATE NONCLUSTERED INDEX IX_StockBalance_StorageLocation ON dbo.StockBalance (StorageLocationId) WHERE StorageLocationId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockBalance_StockBatch ON dbo.StockBalance (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockBalance_StockStatus ON dbo.StockBalance (StockStatusId);
GO
