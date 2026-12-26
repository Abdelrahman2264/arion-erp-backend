SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Plain indexes for defect reports by model, batch, supplier and component
CREATE TABLE dbo.DefectRecord (
    Id               BIGINT        NOT NULL IDENTITY(1,1),
    InspectionLineId BIGINT        NOT NULL,
    DefectTypeId     BIGINT        NOT NULL,
    SeverityLevelId  BIGINT        NOT NULL,
    ChecklistPointId BIGINT        NULL,  -- Failed checklist point
    ComponentItemId  BIGINT        NULL,  -- Defective component
    Quantity         INT           NOT NULL CONSTRAINT DF_DefectRecord_Quantity DEFAULT 1,
    Notes            NVARCHAR(500) NULL,
    InspectorId      BIGINT        NOT NULL,
    RecordedAt       DATETIME2(3)  NOT NULL,
    IsDeleted        BIT           NOT NULL CONSTRAINT DF_DefectRecord_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_DefectRecord_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT        NOT NULL,
    UpdatedAt        DATETIME2(3)  NULL,
    UpdatedById      BIGINT        NULL,
    RowVersion       ROWVERSION    NOT NULL,
    DeletedAt        DATETIME2(3)  NULL,
    DeletedById      BIGINT        NULL,

    CONSTRAINT PK_DefectRecord PRIMARY KEY (Id),
    CONSTRAINT FK_DefectRecord_InspectionLineId FOREIGN KEY (InspectionLineId) REFERENCES dbo.InspectionLine(Id),
    CONSTRAINT FK_DefectRecord_DefectTypeId FOREIGN KEY (DefectTypeId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_DefectRecord_SeverityLevelId FOREIGN KEY (SeverityLevelId) REFERENCES dbo.SeverityLevel(Id),
    CONSTRAINT FK_DefectRecord_ChecklistPointId FOREIGN KEY (ChecklistPointId) REFERENCES dbo.ChecklistPoint(Id),
    CONSTRAINT FK_DefectRecord_ComponentItemId FOREIGN KEY (ComponentItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_DefectRecord_InspectorId FOREIGN KEY (InspectorId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DefectRecord_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DefectRecord_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DefectRecord_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_DefectRecord_DefectType
    ON dbo.DefectRecord (DefectTypeId);

CREATE INDEX IX_DefectRecord_Component
    ON dbo.DefectRecord (ComponentItemId);

CREATE INDEX IX_DefectRecord_InspectionLine
    ON dbo.DefectRecord (InspectionLineId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DefectRecord_ChecklistPoint ON dbo.DefectRecord (ChecklistPointId) WHERE ChecklistPointId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DefectRecord_Inspector ON dbo.DefectRecord (InspectorId);
CREATE NONCLUSTERED INDEX IX_DefectRecord_SeverityLevel ON dbo.DefectRecord (SeverityLevelId);
GO
