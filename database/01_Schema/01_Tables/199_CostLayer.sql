SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.CostLayer (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    StockBatchId      BIGINT        NULL,
    WarehouseId       BIGINT        NOT NULL,
    ItemId            BIGINT        NOT NULL,
    ReceivedAt        DATETIME2(3)  NOT NULL,  -- FIFO order: oldest ReceivedAt is consumed first
    OriginalQuantity  DECIMAL(18,3) NOT NULL,
    RemainingQuantity DECIMAL(18,3) NOT NULL,
    UnitCostBase      DECIMAL(18,4) NOT NULL,
    SourceMovementId  BIGINT        NOT NULL,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_CostLayer_CreatedAt DEFAULT SYSUTCDATETIME(),
    UpdatedAt         DATETIME2(3)  NULL,
    RowVersion        ROWVERSION    NOT NULL,

    CONSTRAINT PK_CostLayer PRIMARY KEY (Id),
    CONSTRAINT CK_CostLayer CHECK (RemainingQuantity BETWEEN 0 AND OriginalQuantity),
    CONSTRAINT FK_CostLayer_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_CostLayer_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_CostLayer_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_CostLayer_SourceMovementId FOREIGN KEY (SourceMovementId) REFERENCES dbo.StockMovement(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_CostLayer_StockBatch ON dbo.CostLayer (StockBatchId);
CREATE NONCLUSTERED INDEX IX_CostLayer_Item ON dbo.CostLayer (ItemId);
CREATE NONCLUSTERED INDEX IX_CostLayer_Fifo ON dbo.CostLayer (ItemId, WarehouseId, StockBatchId, ReceivedAt, Id);
CREATE NONCLUSTERED INDEX IX_CostLayer_SourceMovement ON dbo.CostLayer (SourceMovementId);
GO
