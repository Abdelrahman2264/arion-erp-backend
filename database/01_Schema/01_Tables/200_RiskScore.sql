SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- One current row per subject
CREATE TABLE dbo.RiskScore (
    Id                BIGINT       NOT NULL IDENTITY(1,1),
    AiModelVersionId  BIGINT       NOT NULL,
    SubjectType       NVARCHAR(11) NOT NULL,
    ProductModelId    BIGINT       NULL,
    ProductionBatchId BIGINT       NULL,
    StockBatchId      BIGINT       NULL,      -- Supplier lot
    Score             DECIMAL(5,2) NOT NULL,  -- 0 to 100
    RiskLevel         NVARCHAR(6)  NOT NULL,  -- Bands come from BusinessLimit
    ComputedAt        DATETIME2(3) NOT NULL,
    IsCurrent         BIT          NOT NULL,
    AiJobId           BIGINT       NULL,
    IsDeleted         BIT          NOT NULL CONSTRAINT DF_RiskScore_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3) NOT NULL CONSTRAINT DF_RiskScore_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT       NOT NULL,
    UpdatedAt         DATETIME2(3) NULL,
    UpdatedById       BIGINT       NULL,
    RowVersion        ROWVERSION   NOT NULL,
    DeletedAt         DATETIME2(3) NULL,
    DeletedById       BIGINT       NULL,

    CONSTRAINT PK_RiskScore PRIMARY KEY (Id),
    CONSTRAINT CK_RiskScore_SubjectType CHECK (SubjectType IN ('Model','Batch','SupplierLot')),
    CONSTRAINT CK_RiskScore CHECK (
        Score BETWEEN 0 AND 100
        AND RiskLevel IN ('Low','Medium','High')
        AND (
            (SubjectType = 'Model' AND ProductModelId IS NOT NULL AND ProductionBatchId IS NULL AND StockBatchId IS NULL)
            OR (SubjectType = 'Batch' AND ProductionBatchId IS NOT NULL AND ProductModelId IS NULL AND StockBatchId IS NULL)
            OR (SubjectType = 'SupplierLot' AND StockBatchId IS NOT NULL AND ProductModelId IS NULL AND ProductionBatchId IS NULL)
        )),
    CONSTRAINT FK_RiskScore_AiModelVersionId FOREIGN KEY (AiModelVersionId) REFERENCES dbo.AiModelVersion(Id),
    CONSTRAINT FK_RiskScore_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_RiskScore_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_RiskScore_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_RiskScore_AiJobId FOREIGN KEY (AiJobId) REFERENCES dbo.AiJob(Id),
    CONSTRAINT FK_RiskScore_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RiskScore_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RiskScore_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_RiskScore_CurrentModel
    ON dbo.RiskScore (ProductModelId)
    WHERE IsCurrent = 1 AND SubjectType = 'Model' AND IsDeleted = 0;

CREATE UNIQUE INDEX UX_RiskScore_CurrentBatch
    ON dbo.RiskScore (ProductionBatchId)
    WHERE IsCurrent = 1 AND SubjectType = 'Batch' AND IsDeleted = 0;

CREATE UNIQUE INDEX UX_RiskScore_CurrentSupplierLot
    ON dbo.RiskScore (StockBatchId)
    WHERE IsCurrent = 1 AND SubjectType = 'SupplierLot' AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_RiskScore_AiModelVersion ON dbo.RiskScore (AiModelVersionId);
CREATE NONCLUSTERED INDEX IX_RiskScore_ProductModel ON dbo.RiskScore (ProductModelId) WHERE ProductModelId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RiskScore_ProductionBatch ON dbo.RiskScore (ProductionBatchId) WHERE ProductionBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RiskScore_StockBatch ON dbo.RiskScore (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RiskScore_AiJob ON dbo.RiskScore (AiJobId) WHERE AiJobId IS NOT NULL;
GO
