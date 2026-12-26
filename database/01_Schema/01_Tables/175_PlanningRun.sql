SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PlanningRun_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Calculated, AwaitingMaterial, ReadyForRelease, Released, Superseded, Cancelled
CREATE TABLE dbo.PlanningRun (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    SalesOrderId         BIGINT        NOT NULL,
    RunNo                INT           NOT NULL,
    IsCurrent            BIT           NOT NULL,
    TriggerType          NVARCHAR(20)  NOT NULL,
    DefaultFactoryId     BIGINT        NOT NULL,  -- Factory with best stock availability
    FinalFactoryId       BIGINT        NOT NULL,  -- Differs from the default only after an approved override
    AvailabilityResult   NVARCHAR(7)   NOT NULL,
    PlannedAt            DATETIME2(3)  NOT NULL,
    PromisedDeliveryDate DATE          NULL,
    PromiseBasis         NVARCHAR(300) NULL,      -- Duration and supplier lead time used
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    Notes                NVARCHAR(500) NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_PlanningRun_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_PlanningRun_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_PlanningRun_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_PlanningRun PRIMARY KEY (Id),
    CONSTRAINT CK_PlanningRun_TriggerType CHECK (TriggerType IN ('Initial','OrderChange','ShortageCovered','ScrapReplacement','SupplierDelay')),
    CONSTRAINT CK_PlanningRun_AvailabilityResult CHECK (AvailabilityResult IN ('All','Partial','None')),
    CONSTRAINT FK_PlanningRun_SalesOrderId FOREIGN KEY (SalesOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_PlanningRun_DefaultFactoryId FOREIGN KEY (DefaultFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_PlanningRun_FinalFactoryId FOREIGN KEY (FinalFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_PlanningRun_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PlanningRun_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PlanningRun_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PlanningRun_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PlanningRun_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PlanningRun
    ON dbo.PlanningRun (SalesOrderId, RunNo)
    WHERE IsDeleted = 0;

-- One current run per order
CREATE UNIQUE INDEX UX_PlanningRun_Current
    ON dbo.PlanningRun (SalesOrderId)
    WHERE IsCurrent = 1 AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PlanningRun_DefaultFactory ON dbo.PlanningRun (DefaultFactoryId);
CREATE NONCLUSTERED INDEX IX_PlanningRun_FinalFactory ON dbo.PlanningRun (FinalFactoryId);
CREATE NONCLUSTERED INDEX IX_PlanningRun_StatusDocumentTypeId_StatusId ON dbo.PlanningRun (StatusDocumentTypeId, StatusId);
GO
