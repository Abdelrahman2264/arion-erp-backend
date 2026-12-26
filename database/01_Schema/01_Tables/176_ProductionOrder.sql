SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_ProductionOrder_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Planned, Released, InProgress, Completed, Cancelled
-- TRIGGER: at most one non-cancelled original order (ReplacesProductionOrderId IS NULL) per SalesOrderLineId
CREATE TABLE dbo.ProductionOrder (
    Id                        BIGINT        NOT NULL IDENTITY(1,1),
    ProductionOrderNumber     NVARCHAR(30)  NOT NULL,
    SalesOrderLineId          BIGINT        NOT NULL,
    PlanningRunId             BIGINT        NOT NULL,
    ProductModelId            BIGINT        NOT NULL,
    BomId                     BIGINT        NOT NULL,  -- BOM version used
    FactoryId                 BIGINT        NOT NULL,  -- Production factory
    Quantity                  INT           NOT NULL,  -- Units to produce
    ReplacesProductionOrderId BIGINT        NULL,      -- Replacement order after scrap
    PlannedStartDate          DATE          NOT NULL,
    PlannedEndDate            DATE          NOT NULL,
    ActualStartAt             DATETIME2(3)  NULL,
    ActualEndAt               DATETIME2(3)  NULL,
    ActualDurationDays        DECIMAL(9,2)  NULL,      -- Feeds ModelLeadTime
    SupervisorId              BIGINT        NULL,
    ReleasedAt                DATETIME2(3)  NULL,
    ReleasedById              BIGINT        NULL,      -- Approver of the release
    CompletedQuantity         INT           NOT NULL,
    ScrappedQuantity          INT           NOT NULL,
    StatusDocumentTypeId      BIGINT        NOT NULL,
    StatusId                  BIGINT        NOT NULL,
    Notes                     NVARCHAR(500) NULL,
    IsSimulated               BIT           NOT NULL CONSTRAINT DF_ProductionOrder_IsSimulated DEFAULT 0,
    IsDeleted                 BIT           NOT NULL CONSTRAINT DF_ProductionOrder_IsDeleted DEFAULT 0,
    CreatedAt                 DATETIME2(3)  NOT NULL CONSTRAINT DF_ProductionOrder_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById               BIGINT        NOT NULL,
    UpdatedAt                 DATETIME2(3)  NULL,
    UpdatedById               BIGINT        NULL,
    RowVersion                ROWVERSION    NOT NULL,
    DeletedAt                 DATETIME2(3)  NULL,
    DeletedById               BIGINT        NULL,

    CONSTRAINT PK_ProductionOrder PRIMARY KEY (Id),
    CONSTRAINT CK_ProductionOrder CHECK (Quantity > 0 AND PlannedEndDate >= PlannedStartDate AND CompletedQuantity + ScrappedQuantity <= Quantity),
    CONSTRAINT FK_ProductionOrder_SalesOrderLineId FOREIGN KEY (SalesOrderLineId) REFERENCES dbo.SalesOrderLine(Id),
    CONSTRAINT FK_ProductionOrder_PlanningRunId FOREIGN KEY (PlanningRunId) REFERENCES dbo.PlanningRun(Id),
    CONSTRAINT FK_ProductionOrder_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_ProductionOrder_BomId FOREIGN KEY (BomId) REFERENCES dbo.Bom(Id),
    CONSTRAINT FK_ProductionOrder_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_ProductionOrder_ReplacesProductionOrderId FOREIGN KEY (ReplacesProductionOrderId) REFERENCES dbo.ProductionOrder(Id),
    CONSTRAINT FK_ProductionOrder_SupervisorId FOREIGN KEY (SupervisorId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductionOrder_ReleasedById FOREIGN KEY (ReleasedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductionOrder_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ProductionOrder_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_ProductionOrder_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductionOrder_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductionOrder_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ProductionOrder_Number
    ON dbo.ProductionOrder (ProductionOrderNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ProductionOrder_SalesOrderLine ON dbo.ProductionOrder (SalesOrderLineId);
CREATE NONCLUSTERED INDEX IX_ProductionOrder_PlanningRun ON dbo.ProductionOrder (PlanningRunId);
CREATE NONCLUSTERED INDEX IX_ProductionOrder_ProductModel ON dbo.ProductionOrder (ProductModelId);
CREATE NONCLUSTERED INDEX IX_ProductionOrder_Bom ON dbo.ProductionOrder (BomId);
CREATE NONCLUSTERED INDEX IX_ProductionOrder_Factory ON dbo.ProductionOrder (FactoryId);
CREATE NONCLUSTERED INDEX IX_ProductionOrder_ReplacesProductionOrder ON dbo.ProductionOrder (ReplacesProductionOrderId) WHERE ReplacesProductionOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ProductionOrder_Supervisor ON dbo.ProductionOrder (SupervisorId) WHERE SupervisorId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ProductionOrder_ReleasedBy ON dbo.ProductionOrder (ReleasedById) WHERE ReleasedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ProductionOrder_StatusDocumentTypeId_StatusId ON dbo.ProductionOrder (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_ProductionOrder_PlannedStartDate ON dbo.ProductionOrder (PlannedStartDate);
GO
