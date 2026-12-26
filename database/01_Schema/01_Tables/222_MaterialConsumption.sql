SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.MaterialConsumption (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    ProductionOrderId BIGINT        NOT NULL,
    ProductionBatchId BIGINT        NULL,
    ComponentItemId   BIGINT        NOT NULL,
    UnitOfMeasureId   BIGINT        NOT NULL,
    PlannedQuantity   DECIMAL(18,3) NOT NULL,  -- From the BOM
    ActualQuantity    DECIMAL(18,3) NOT NULL,
    VarianceQuantity  AS (ActualQuantity - PlannedQuantity) PERSISTED,
    UnitCostBase      DECIMAL(18,4) NOT NULL,
    StockIssueLineId  BIGINT        NULL,
    AssemblyIssueId   BIGINT        NULL,      -- Set when consumption replaces a defective component
    ConsumedAt        DATETIME2(3)  NOT NULL,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_MaterialConsumption_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_MaterialConsumption_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_MaterialConsumption PRIMARY KEY (Id),
    CONSTRAINT FK_MaterialConsumption_ProductionOrderId FOREIGN KEY (ProductionOrderId) REFERENCES dbo.ProductionOrder(Id),
    CONSTRAINT FK_MaterialConsumption_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_MaterialConsumption_ComponentItemId FOREIGN KEY (ComponentItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_MaterialConsumption_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_MaterialConsumption_StockIssueLineId FOREIGN KEY (StockIssueLineId) REFERENCES dbo.StockIssueLine(Id),
    CONSTRAINT FK_MaterialConsumption_AssemblyIssueId FOREIGN KEY (AssemblyIssueId) REFERENCES dbo.AssemblyIssue(Id),
    CONSTRAINT FK_MaterialConsumption_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_MaterialConsumption_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_MaterialConsumption_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_MaterialConsumption_ProductionOrder ON dbo.MaterialConsumption (ProductionOrderId);
CREATE NONCLUSTERED INDEX IX_MaterialConsumption_ProductionBatch ON dbo.MaterialConsumption (ProductionBatchId) WHERE ProductionBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_MaterialConsumption_ComponentItem ON dbo.MaterialConsumption (ComponentItemId);
CREATE NONCLUSTERED INDEX IX_MaterialConsumption_StockIssueLine ON dbo.MaterialConsumption (StockIssueLineId) WHERE StockIssueLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_MaterialConsumption_AssemblyIssue ON dbo.MaterialConsumption (AssemblyIssueId) WHERE AssemblyIssueId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_MaterialConsumption_UnitOfMeasure ON dbo.MaterialConsumption (UnitOfMeasureId);
GO
