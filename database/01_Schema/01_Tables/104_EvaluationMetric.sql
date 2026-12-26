SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- NULLs compare equal in a UNIQUE index, so there is one overall row per metric
CREATE TABLE dbo.EvaluationMetric (
    Id               BIGINT        NOT NULL IDENTITY(1,1),
    AiModelVersionId BIGINT        NOT NULL,
    MetricCode       NVARCHAR(10)  NOT NULL,
    ProductLineId    BIGINT        NULL,  -- Forecast metrics per product line
    DefectTypeId     BIGINT        NULL,  -- Classification metrics per class
    MetricValue      DECIMAL(18,6) NOT NULL,
    BaselineValue    DECIMAL(18,6) NULL,
    MeetsTarget      BIT           NULL,  -- Compared with the target in BusinessLimit
    EvaluatedAt      DATETIME2(3)  NOT NULL,
    IsDeleted        BIT           NOT NULL CONSTRAINT DF_EvaluationMetric_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_EvaluationMetric_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT        NOT NULL,
    UpdatedAt        DATETIME2(3)  NULL,
    UpdatedById      BIGINT        NULL,
    RowVersion       ROWVERSION    NOT NULL,
    DeletedAt        DATETIME2(3)  NULL,
    DeletedById      BIGINT        NULL,

    CONSTRAINT PK_EvaluationMetric PRIMARY KEY (Id),
    CONSTRAINT CK_EvaluationMetric_MetricCode CHECK (MetricCode IN ('MAPE','RMSE','Precision','Recall','F1','MacroF1','Accuracy')),
    CONSTRAINT FK_EvaluationMetric_AiModelVersionId FOREIGN KEY (AiModelVersionId) REFERENCES dbo.AiModelVersion(Id),
    CONSTRAINT FK_EvaluationMetric_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_EvaluationMetric_DefectTypeId FOREIGN KEY (DefectTypeId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_EvaluationMetric_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_EvaluationMetric_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_EvaluationMetric_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_EvaluationMetric
    ON dbo.EvaluationMetric (AiModelVersionId, MetricCode, ProductLineId, DefectTypeId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_EvaluationMetric_ProductLine ON dbo.EvaluationMetric (ProductLineId) WHERE ProductLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_EvaluationMetric_DefectType ON dbo.EvaluationMetric (DefectTypeId) WHERE DefectTypeId IS NOT NULL;
GO
