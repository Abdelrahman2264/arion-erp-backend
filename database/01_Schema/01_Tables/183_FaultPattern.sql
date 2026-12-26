SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: the reference matching ScopeType must be set (Model needs ProductModelId, Batch needs ProductionBatchId, Supplier needs SupplierId, Component needs ComponentItemId)
CREATE TABLE dbo.FaultPattern (
    Id                BIGINT       NOT NULL IDENTITY(1,1),
    AiJobId           BIGINT       NOT NULL,
    ScopeType         NVARCHAR(9)  NOT NULL,
    ProductModelId    BIGINT       NULL,
    ProductionBatchId BIGINT       NULL,
    SupplierId        BIGINT       NULL,
    ComponentItemId   BIGINT       NULL,
    DefectTypeId      BIGINT       NOT NULL,
    OccurrenceCount   INT          NOT NULL,
    SharePercent      DECIMAL(9,4) NOT NULL,
    PeriodStart       DATE         NOT NULL,
    PeriodEnd         DATE         NOT NULL,
    IsRecurring       BIT          NOT NULL,
    IsDeleted         BIT          NOT NULL CONSTRAINT DF_FaultPattern_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3) NOT NULL CONSTRAINT DF_FaultPattern_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT       NOT NULL,
    UpdatedAt         DATETIME2(3) NULL,
    UpdatedById       BIGINT       NULL,
    RowVersion        ROWVERSION   NOT NULL,
    DeletedAt         DATETIME2(3) NULL,
    DeletedById       BIGINT       NULL,

    CONSTRAINT PK_FaultPattern PRIMARY KEY (Id),
    CONSTRAINT CK_FaultPattern_ScopeType CHECK (ScopeType IN ('Model','Batch','Supplier','Component')),
    CONSTRAINT CK_FaultPattern_Period CHECK (PeriodEnd >= PeriodStart),
    CONSTRAINT FK_FaultPattern_AiJobId FOREIGN KEY (AiJobId) REFERENCES dbo.AiJob(Id),
    CONSTRAINT FK_FaultPattern_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_FaultPattern_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_FaultPattern_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_FaultPattern_ComponentItemId FOREIGN KEY (ComponentItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_FaultPattern_DefectTypeId FOREIGN KEY (DefectTypeId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_FaultPattern_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FaultPattern_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FaultPattern_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_FaultPattern_AiJob ON dbo.FaultPattern (AiJobId);
CREATE NONCLUSTERED INDEX IX_FaultPattern_ProductModel ON dbo.FaultPattern (ProductModelId) WHERE ProductModelId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FaultPattern_ProductionBatch ON dbo.FaultPattern (ProductionBatchId) WHERE ProductionBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FaultPattern_Supplier ON dbo.FaultPattern (SupplierId) WHERE SupplierId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FaultPattern_ComponentItem ON dbo.FaultPattern (ComponentItemId) WHERE ComponentItemId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FaultPattern_DefectType ON dbo.FaultPattern (DefectTypeId);
GO
