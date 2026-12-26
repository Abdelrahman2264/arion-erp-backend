SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_ProductionBatch_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Pending, MaterialsIssued, InAssembly, AssemblyComplete, AwaitingFinalQC, Completed
CREATE TABLE dbo.ProductionBatch (
    Id                         BIGINT       NOT NULL IDENTITY(1,1),
    BatchNumber                NVARCHAR(30) NOT NULL,  -- Barcode value, same number series as stock batches
    ProductionOrderId          BIGINT       NOT NULL,
    Quantity                   INT          NOT NULL,
    CompletedQuantity          INT          NOT NULL,  -- Supports partial completion
    SupervisorId               BIGINT       NULL,
    StartedAt                  DATETIME2(3) NULL,
    CompletedAt                DATETIME2(3) NULL,
    FinalInspectionRequestedAt DATETIME2(3) NULL,
    StatusDocumentTypeId       BIGINT       NOT NULL,
    StatusId                   BIGINT       NOT NULL,
    IsSimulated                BIT          NOT NULL CONSTRAINT DF_ProductionBatch_IsSimulated DEFAULT 0,
    IsDeleted                  BIT          NOT NULL CONSTRAINT DF_ProductionBatch_IsDeleted DEFAULT 0,
    CreatedAt                  DATETIME2(3) NOT NULL CONSTRAINT DF_ProductionBatch_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                BIGINT       NOT NULL,
    UpdatedAt                  DATETIME2(3) NULL,
    UpdatedById                BIGINT       NULL,
    RowVersion                 ROWVERSION   NOT NULL,
    DeletedAt                  DATETIME2(3) NULL,
    DeletedById                BIGINT       NULL,

    CONSTRAINT PK_ProductionBatch PRIMARY KEY (Id),
    CONSTRAINT CK_ProductionBatch_BatchNumber CHECK (BatchNumber NOT LIKE '%[^A-Z0-9-]%'),
    CONSTRAINT CK_ProductionBatch_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_ProductionBatch_CompletedQuantity CHECK (CompletedQuantity <= Quantity),
    CONSTRAINT FK_ProductionBatch_ProductionOrderId FOREIGN KEY (ProductionOrderId) REFERENCES dbo.ProductionOrder(Id),
    CONSTRAINT FK_ProductionBatch_SupervisorId FOREIGN KEY (SupervisorId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductionBatch_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ProductionBatch_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_ProductionBatch_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductionBatch_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductionBatch_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ProductionBatch_Number
    ON dbo.ProductionBatch (BatchNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ProductionBatch_ProductionOrder ON dbo.ProductionBatch (ProductionOrderId);
CREATE NONCLUSTERED INDEX IX_ProductionBatch_Supervisor ON dbo.ProductionBatch (SupervisorId) WHERE SupervisorId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ProductionBatch_StatusDocumentTypeId_StatusId ON dbo.ProductionBatch (StatusDocumentTypeId, StatusId);
GO
