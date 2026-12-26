SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_NonConformanceReport_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, PendingApproval, Decided, Closed
-- TRIGGER OR APPLICATION: Incoming needs InspectionId and StockBatchId; Final and Return need InspectionId and UnitId; Assembly needs AssemblyIssueId and UnitId
CREATE TABLE dbo.NonConformanceReport (
    Id                   BIGINT         NOT NULL IDENTITY(1,1),
    NcrNumber            NVARCHAR(30)   NOT NULL,
    SourceType           NVARCHAR(10)   NOT NULL,
    InspectionId         BIGINT         NULL,
    AssemblyIssueId      BIGINT         NULL,
    ItemId               BIGINT         NULL,
    UnitId               BIGINT         NULL,
    StockBatchId         BIGINT         NULL,
    ProductionBatchId    BIGINT         NULL,
    SupplierId           BIGINT         NULL,
    FactoryId            BIGINT         NOT NULL,
    Quantity             DECIMAL(18,3)  NOT NULL,
    DefectSummary        NVARCHAR(1000) NULL,
    SeverityLevelId      BIGINT         NULL,
    DispositionId        BIGINT         NULL,  -- Release, AcceptWithDeviation, Rework, ReplaceComponent, ReturnToSupplier, Scrap, Restock
    DecidedById          BIGINT         NULL,
    DecidedAt            DATETIME2(3)   NULL,
    DecisionNotes        NVARCHAR(1000) NULL,
    StatusDocumentTypeId BIGINT         NOT NULL,
    StatusId             BIGINT         NOT NULL,
    IsSimulated          BIT            NOT NULL CONSTRAINT DF_NonConformanceReport_IsSimulated DEFAULT 0,
    IsDeleted            BIT            NOT NULL CONSTRAINT DF_NonConformanceReport_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)   NOT NULL CONSTRAINT DF_NonConformanceReport_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT         NOT NULL,
    UpdatedAt            DATETIME2(3)   NULL,
    UpdatedById          BIGINT         NULL,
    RowVersion           ROWVERSION     NOT NULL,
    DeletedAt            DATETIME2(3)   NULL,
    DeletedById          BIGINT         NULL,

    CONSTRAINT PK_NonConformanceReport PRIMARY KEY (Id),
    CONSTRAINT CK_NCR_Source CHECK (SourceType IN ('Incoming','Final','Return','Assembly') AND Quantity > 0),
    CONSTRAINT FK_NonConformanceReport_InspectionId FOREIGN KEY (InspectionId) REFERENCES dbo.Inspection(Id),
    CONSTRAINT FK_NonConformanceReport_AssemblyIssueId FOREIGN KEY (AssemblyIssueId) REFERENCES dbo.AssemblyIssue(Id),
    CONSTRAINT FK_NonConformanceReport_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_NonConformanceReport_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_NonConformanceReport_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_NonConformanceReport_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_NonConformanceReport_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_NonConformanceReport_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_NonConformanceReport_SeverityLevelId FOREIGN KEY (SeverityLevelId) REFERENCES dbo.SeverityLevel(Id),
    CONSTRAINT FK_NonConformanceReport_DispositionId FOREIGN KEY (DispositionId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_NonConformanceReport_DecidedById FOREIGN KEY (DecidedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NonConformanceReport_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_NonConformanceReport_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_NonConformanceReport_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NonConformanceReport_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NonConformanceReport_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_NCR_Number
    ON dbo.NonConformanceReport (NcrNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_Inspection ON dbo.NonConformanceReport (InspectionId) WHERE InspectionId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_AssemblyIssue ON dbo.NonConformanceReport (AssemblyIssueId) WHERE AssemblyIssueId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_Item ON dbo.NonConformanceReport (ItemId) WHERE ItemId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_Unit ON dbo.NonConformanceReport (UnitId) WHERE UnitId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_StockBatch ON dbo.NonConformanceReport (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_ProductionBatch ON dbo.NonConformanceReport (ProductionBatchId) WHERE ProductionBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_Supplier ON dbo.NonConformanceReport (SupplierId) WHERE SupplierId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_Factory ON dbo.NonConformanceReport (FactoryId);
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_DecidedBy ON dbo.NonConformanceReport (DecidedById) WHERE DecidedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_StatusDocumentTypeId_StatusId ON dbo.NonConformanceReport (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_SeverityLevel ON dbo.NonConformanceReport (SeverityLevelId) WHERE SeverityLevelId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NonConformanceReport_Disposition ON dbo.NonConformanceReport (DispositionId) WHERE DispositionId IS NOT NULL;
GO
