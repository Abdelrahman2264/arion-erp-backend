SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.FaultFeatureRow (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    TrainingDatasetId    BIGINT        NOT NULL,
    ProductModelId       BIGINT        NOT NULL,
    ProductionBatchId    BIGINT        NOT NULL,
    UnitsInspected       INT           NOT NULL,
    UnitsFailed          INT           NOT NULL,
    DefectCount          INT           NOT NULL,
    ReworkCount          INT           NOT NULL,
    ScrapCount           INT           NOT NULL,
    MainDefectTypeId     BIGINT        NULL,
    SupplierRiskIndex    DECIMAL(9,4)  NULL,
    TicketCount          INT           NOT NULL,
    TicketsPerUnit       DECIMAL(9,4)  NULL,
    FaultCategoryLabelId BIGINT        NULL,  -- Training label: most common ticket fault category
    FeaturesJson         NVARCHAR(MAX) NULL,
    DataCutoffAt         DATETIME2(3)  NOT NULL,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_FaultFeatureRow_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_FaultFeatureRow_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_FaultFeatureRow PRIMARY KEY (Id),
    CONSTRAINT CK_FaultFeatureRow_UnitsFailed CHECK (UnitsFailed <= UnitsInspected),
    CONSTRAINT CK_FaultFeatureRow_FeaturesJson CHECK (FeaturesJson IS NULL OR ISJSON(FeaturesJson) = 1),
    CONSTRAINT FK_FaultFeatureRow_TrainingDatasetId FOREIGN KEY (TrainingDatasetId) REFERENCES dbo.TrainingDataset(Id),
    CONSTRAINT FK_FaultFeatureRow_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_FaultFeatureRow_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_FaultFeatureRow_MainDefectTypeId FOREIGN KEY (MainDefectTypeId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_FaultFeatureRow_FaultCategoryLabelId FOREIGN KEY (FaultCategoryLabelId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_FaultFeatureRow_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FaultFeatureRow_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FaultFeatureRow_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_FaultFeatureRow
    ON dbo.FaultFeatureRow (TrainingDatasetId, ProductionBatchId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_FaultFeatureRow_ProductModel ON dbo.FaultFeatureRow (ProductModelId);
CREATE NONCLUSTERED INDEX IX_FaultFeatureRow_ProductionBatch ON dbo.FaultFeatureRow (ProductionBatchId);
CREATE NONCLUSTERED INDEX IX_FaultFeatureRow_MainDefectType ON dbo.FaultFeatureRow (MainDefectTypeId) WHERE MainDefectTypeId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FaultFeatureRow_FaultCategoryLabel ON dbo.FaultFeatureRow (FaultCategoryLabelId) WHERE FaultCategoryLabelId IS NOT NULL;
GO
