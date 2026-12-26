SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_TrainingDataset_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Building, Ready, Failed, Retired
CREATE TABLE dbo.TrainingDataset (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    DatasetCode          NVARCHAR(40)  NOT NULL,
    Purpose              NVARCHAR(8)   NOT NULL,
    DataFromDate         DATE          NOT NULL,
    DataToDate           DATE          NOT NULL,
    AsOfAt               DATETIME2(3)  NOT NULL,  -- Time the data was read; later changes are excluded
    FactoryId            BIGINT        NULL,      -- NULL means all factories
    SourceModules        NVARCHAR(200) NOT NULL,
    [RowCount]           INT           NOT NULL,
    RandomSeed           INT           NULL,
    AiJobId              BIGINT        NULL,      -- Job that built it
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    Notes                NVARCHAR(500) NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_TrainingDataset_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_TrainingDataset_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_TrainingDataset_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_TrainingDataset PRIMARY KEY (Id),
    CONSTRAINT CK_TrainingDataset_Purpose CHECK (Purpose IN ('Forecast','Fault')),
    CONSTRAINT CK_TrainingDataset_DataToDate CHECK (DataToDate >= DataFromDate),
    CONSTRAINT FK_TrainingDataset_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_TrainingDataset_AiJobId FOREIGN KEY (AiJobId) REFERENCES dbo.AiJob(Id),
    CONSTRAINT FK_TrainingDataset_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_TrainingDataset_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_TrainingDataset_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TrainingDataset_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TrainingDataset_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TrainingDataset_Code
    ON dbo.TrainingDataset (DatasetCode);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TrainingDataset_Factory ON dbo.TrainingDataset (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TrainingDataset_AiJob ON dbo.TrainingDataset (AiJobId) WHERE AiJobId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TrainingDataset_StatusDocumentTypeId_StatusId ON dbo.TrainingDataset (StatusDocumentTypeId, StatusId);
GO
