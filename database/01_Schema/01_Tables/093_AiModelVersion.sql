SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_AiModelVersion_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Candidate, Active, Retired
-- TRIGGER: IsActiveVersion is kept equal to the Active status
CREATE TABLE dbo.AiModelVersion (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    AiModelId            BIGINT        NOT NULL,
    VersionNo            INT           NOT NULL,
    Algorithm            NVARCHAR(60)  NOT NULL,
    IsBaseline           BIT           NOT NULL,
    TrainingDatasetId    BIGINT        NULL,
    TrainingFromDate     DATE          NULL,
    TrainingToDate       DATE          NULL,
    HoldoutFromDate      DATE          NULL,
    HoldoutToDate        DATE          NULL,      -- Time-based hold-out, never shuffled
    RandomSeed           INT           NULL,
    HyperparametersJson  NVARCHAR(MAX) NULL,
    ClassImbalanceMethod NVARCHAR(60)  NULL,
    ArtifactStorageKey   NVARCHAR(500) NULL,      -- Serialized model file
    AiJobId              BIGINT        NULL,
    TrainedAt            DATETIME2(3)  NOT NULL,
    IsActiveVersion      BIT           NOT NULL,  -- One active version per model; kept equal to the active status
    ActivatedAt          DATETIME2(3)  NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_AiModelVersion_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_AiModelVersion_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_AiModelVersion_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_AiModelVersion PRIMARY KEY (Id),
    CONSTRAINT CK_AiModelVersion_TrainingToDate CHECK (TrainingFromDate IS NULL OR TrainingToDate IS NULL OR TrainingToDate >= TrainingFromDate),
    CONSTRAINT CK_AiModelVersion_HoldoutToDate CHECK (HoldoutFromDate IS NULL OR HoldoutToDate IS NULL OR HoldoutToDate >= HoldoutFromDate),
    CONSTRAINT FK_AiModelVersion_AiModelId FOREIGN KEY (AiModelId) REFERENCES dbo.AiModel(Id),
    CONSTRAINT FK_AiModelVersion_TrainingDatasetId FOREIGN KEY (TrainingDatasetId) REFERENCES dbo.TrainingDataset(Id),
    CONSTRAINT FK_AiModelVersion_AiJobId FOREIGN KEY (AiJobId) REFERENCES dbo.AiJob(Id),
    CONSTRAINT FK_AiModelVersion_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_AiModelVersion_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_AiModelVersion_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AiModelVersion_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AiModelVersion_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AiModelVersion
    ON dbo.AiModelVersion (AiModelId, VersionNo)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_AiModelVersion_Active
    ON dbo.AiModelVersion (AiModelId)
    WHERE IsActiveVersion = 1 AND IsBaseline = 0 AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_AiModelVersion_TrainingDataset ON dbo.AiModelVersion (TrainingDatasetId) WHERE TrainingDatasetId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AiModelVersion_AiJob ON dbo.AiModelVersion (AiJobId) WHERE AiJobId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AiModelVersion_StatusDocumentTypeId_StatusId ON dbo.AiModelVersion (StatusDocumentTypeId, StatusId);
GO
