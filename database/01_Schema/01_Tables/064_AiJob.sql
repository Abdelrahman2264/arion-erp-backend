SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_AiJob_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
CREATE TABLE dbo.AiJob (
    Id                   BIGINT         NOT NULL IDENTITY(1,1),
    JobNumber            NVARCHAR(30)   NOT NULL,
    JobType              NVARCHAR(13)   NOT NULL,
    TriggerType          NVARCHAR(9)    NOT NULL,
    TrainingDatasetId    BIGINT         NULL,  -- FK to TrainingDataset added later
    AiModelVersionId     BIGINT         NULL,  -- FK to AiModelVersion added later
    ParametersJson       NVARCHAR(MAX)  NULL,
    AttemptNo            INT            NOT NULL,
    StartedAt            DATETIME2(3)   NULL,
    EndedAt              DATETIME2(3)   NULL,
    FailureReason        NVARCHAR(1000) NULL,
    StatusDocumentTypeId BIGINT         NOT NULL,
    StatusId             BIGINT         NOT NULL,
    IsSimulated          BIT            NOT NULL CONSTRAINT DF_AiJob_IsSimulated DEFAULT 0,
    IsDeleted            BIT            NOT NULL CONSTRAINT DF_AiJob_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)   NOT NULL CONSTRAINT DF_AiJob_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT         NOT NULL,
    UpdatedAt            DATETIME2(3)   NULL,
    UpdatedById          BIGINT         NULL,
    RowVersion           ROWVERSION     NOT NULL,
    DeletedAt            DATETIME2(3)   NULL,
    DeletedById          BIGINT         NULL,

    CONSTRAINT PK_AiJob PRIMARY KEY (Id),
    CONSTRAINT CK_AiJob_JobType CHECK (JobType IN ('DatasetBuild','Training','Scoring','Forecast','Aggregation')),
    CONSTRAINT CK_AiJob_TriggerType CHECK (TriggerType IN ('Scheduled','OnDemand','Event')),
    CONSTRAINT FK_AiJob_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_AiJob_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_AiJob_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AiJob_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AiJob_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AiJob_JobNumber
    ON dbo.AiJob (JobNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_AiJob_StatusDocumentTypeId_StatusId ON dbo.AiJob (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_AiJob_TrainingDataset ON dbo.AiJob (TrainingDatasetId) WHERE TrainingDatasetId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AiJob_AiModelVersion ON dbo.AiJob (AiModelVersionId) WHERE AiModelVersionId IS NOT NULL;
GO
