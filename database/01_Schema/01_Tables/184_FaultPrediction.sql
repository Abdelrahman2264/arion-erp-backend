SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.FaultPrediction (
    Id                    BIGINT       NOT NULL IDENTITY(1,1),
    AiModelVersionId      BIGINT       NOT NULL,
    ProductModelId        BIGINT       NULL,
    ProductionBatchId     BIGINT       NULL,
    PredictedDefectTypeId BIGINT       NOT NULL,
    Probability           DECIMAL(9,6) NOT NULL,
    ComputedAt            DATETIME2(3) NOT NULL,
    IsCurrent             BIT          NOT NULL,
    IsDeleted             BIT          NOT NULL CONSTRAINT DF_FaultPrediction_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3) NOT NULL CONSTRAINT DF_FaultPrediction_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT       NOT NULL,
    UpdatedAt             DATETIME2(3) NULL,
    UpdatedById           BIGINT       NULL,
    RowVersion            ROWVERSION   NOT NULL,
    DeletedAt             DATETIME2(3) NULL,
    DeletedById           BIGINT       NULL,

    CONSTRAINT PK_FaultPrediction PRIMARY KEY (Id),
    CONSTRAINT CK_FaultPrediction CHECK ((ProductModelId IS NOT NULL OR ProductionBatchId IS NOT NULL) AND Probability BETWEEN 0 AND 1),
    CONSTRAINT FK_FaultPrediction_AiModelVersionId FOREIGN KEY (AiModelVersionId) REFERENCES dbo.AiModelVersion(Id),
    CONSTRAINT FK_FaultPrediction_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_FaultPrediction_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_FaultPrediction_PredictedDefectTypeId FOREIGN KEY (PredictedDefectTypeId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_FaultPrediction_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FaultPrediction_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FaultPrediction_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_FaultPrediction_AiModelVersion ON dbo.FaultPrediction (AiModelVersionId);
CREATE NONCLUSTERED INDEX IX_FaultPrediction_ProductModel ON dbo.FaultPrediction (ProductModelId) WHERE ProductModelId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FaultPrediction_ProductionBatch ON dbo.FaultPrediction (ProductionBatchId) WHERE ProductionBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FaultPrediction_PredictedDefectType ON dbo.FaultPrediction (PredictedDefectTypeId);
GO
