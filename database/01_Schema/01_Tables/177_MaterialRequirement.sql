SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.MaterialRequirement (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    PlanningRunId     BIGINT        NOT NULL,
    SalesOrderLineId  BIGINT        NOT NULL,
    BomId             BIGINT        NOT NULL,  -- BOM version used
    ComponentItemId   BIGINT        NOT NULL,
    UnitOfMeasureId   BIGINT        NOT NULL,
    RequiredQuantity  DECIMAL(18,3) NOT NULL,  -- Order quantity times BOM quantity
    AvailableQuantity DECIMAL(18,3) NOT NULL,
    ReservedQuantity  DECIMAL(18,3) NOT NULL,
    ShortageQuantity  DECIMAL(18,3) NOT NULL,
    RequiredByDate    DATE          NULL,
    CoveredAt         DATETIME2(3)  NULL,      -- When the shortage was fully covered
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_MaterialRequirement_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_MaterialRequirement_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_MaterialRequirement PRIMARY KEY (Id),
    CONSTRAINT CK_MaterialRequirement CHECK (ReservedQuantity + ShortageQuantity = RequiredQuantity AND RequiredQuantity >= 0 AND AvailableQuantity >= 0 AND ReservedQuantity >= 0 AND ShortageQuantity >= 0),
    CONSTRAINT FK_MaterialRequirement_PlanningRunId FOREIGN KEY (PlanningRunId) REFERENCES dbo.PlanningRun(Id),
    CONSTRAINT FK_MaterialRequirement_SalesOrderLineId FOREIGN KEY (SalesOrderLineId) REFERENCES dbo.SalesOrderLine(Id),
    CONSTRAINT FK_MaterialRequirement_BomId FOREIGN KEY (BomId) REFERENCES dbo.Bom(Id),
    CONSTRAINT FK_MaterialRequirement_ComponentItemId FOREIGN KEY (ComponentItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_MaterialRequirement_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_MaterialRequirement_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_MaterialRequirement_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_MaterialRequirement_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_MaterialRequirement
    ON dbo.MaterialRequirement (PlanningRunId, SalesOrderLineId, ComponentItemId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_MaterialRequirement_SalesOrderLine ON dbo.MaterialRequirement (SalesOrderLineId);
CREATE NONCLUSTERED INDEX IX_MaterialRequirement_Bom ON dbo.MaterialRequirement (BomId);
CREATE NONCLUSTERED INDEX IX_MaterialRequirement_ComponentItem ON dbo.MaterialRequirement (ComponentItemId);
CREATE NONCLUSTERED INDEX IX_MaterialRequirement_RequiredByDate ON dbo.MaterialRequirement (RequiredByDate);
CREATE NONCLUSTERED INDEX IX_MaterialRequirement_UnitOfMeasure ON dbo.MaterialRequirement (UnitOfMeasureId);
GO
