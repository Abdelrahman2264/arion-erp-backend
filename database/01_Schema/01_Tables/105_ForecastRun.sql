SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_ForecastRun_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Generated, Superseded
CREATE TABLE dbo.ForecastRun (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    AiJobId              BIGINT       NOT NULL,
    AiModelVersionId     BIGINT       NOT NULL,
    Granularity          NVARCHAR(7)  NOT NULL,
    HorizonMonths        TINYINT      NOT NULL,
    RunAt                DATETIME2(3) NOT NULL,
    HistoryThroughDate   DATE         NOT NULL,
    IsCurrent            BIT          NOT NULL,  -- Latest run per granularity
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_ForecastRun_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_ForecastRun_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_ForecastRun_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_ForecastRun PRIMARY KEY (Id),
    CONSTRAINT CK_ForecastRun_Granularity CHECK (Granularity IN ('Monthly','Weekly')),
    CONSTRAINT CK_ForecastRun_HorizonMonths CHECK (HorizonMonths BETWEEN 3 AND 6),
    CONSTRAINT FK_ForecastRun_AiJobId FOREIGN KEY (AiJobId) REFERENCES dbo.AiJob(Id),
    CONSTRAINT FK_ForecastRun_AiModelVersionId FOREIGN KEY (AiModelVersionId) REFERENCES dbo.AiModelVersion(Id),
    CONSTRAINT FK_ForecastRun_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ForecastRun_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_ForecastRun_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastRun_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastRun_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ForecastRun_Current
    ON dbo.ForecastRun (Granularity)
    WHERE IsCurrent = 1 AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ForecastRun_AiJob ON dbo.ForecastRun (AiJobId);
CREATE NONCLUSTERED INDEX IX_ForecastRun_AiModelVersion ON dbo.ForecastRun (AiModelVersionId);
CREATE NONCLUSTERED INDEX IX_ForecastRun_StatusDocumentTypeId_StatusId ON dbo.ForecastRun (StatusDocumentTypeId, StatusId);
GO
