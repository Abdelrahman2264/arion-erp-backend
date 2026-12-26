SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_StockIssue_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Posted, Cancelled
CREATE TABLE dbo.StockIssue (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    IssueNumber          NVARCHAR(30) NOT NULL,
    IssueType            NVARCHAR(10) NOT NULL,
    WarehouseId          BIGINT       NOT NULL,
    FactoryId            BIGINT       NOT NULL,
    ProductionOrderId    BIGINT       NULL,  -- Production issues only
    DeliveryOrderId      BIGINT       NULL,  -- Dispatch only
    SparePartRequestId   BIGINT       NULL,  -- Spare-part issues only
    IssueDate            DATETIME2(3) NOT NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    PostedAt             DATETIME2(3) NULL,
    PostedById           BIGINT       NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_StockIssue_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_StockIssue_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_StockIssue_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_StockIssue PRIMARY KEY (Id),
    CONSTRAINT CK_StockIssue_IssueType CHECK (IssueType IN ('Production','Dispatch','SparePart')),
    CONSTRAINT CK_StockIssue_Type CHECK (
        (IssueType = 'Production' AND ProductionOrderId IS NOT NULL AND DeliveryOrderId IS NULL AND SparePartRequestId IS NULL)
        OR (IssueType = 'Dispatch' AND DeliveryOrderId IS NOT NULL AND ProductionOrderId IS NULL AND SparePartRequestId IS NULL)
        OR (IssueType = 'SparePart' AND SparePartRequestId IS NOT NULL AND ProductionOrderId IS NULL AND DeliveryOrderId IS NULL)),
    CONSTRAINT FK_StockIssue_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StockIssue_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_StockIssue_ProductionOrderId FOREIGN KEY (ProductionOrderId) REFERENCES dbo.ProductionOrder(Id),
    CONSTRAINT FK_StockIssue_DeliveryOrderId FOREIGN KEY (DeliveryOrderId) REFERENCES dbo.DeliveryOrder(Id),
    CONSTRAINT FK_StockIssue_SparePartRequestId FOREIGN KEY (SparePartRequestId) REFERENCES dbo.SparePartRequest(Id),
    CONSTRAINT FK_StockIssue_PostedById FOREIGN KEY (PostedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockIssue_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_StockIssue_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_StockIssue_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockIssue_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockIssue_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StockIssue_Number
    ON dbo.StockIssue (IssueNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockIssue_Warehouse ON dbo.StockIssue (WarehouseId);
CREATE NONCLUSTERED INDEX IX_StockIssue_Factory ON dbo.StockIssue (FactoryId);
CREATE NONCLUSTERED INDEX IX_StockIssue_ProductionOrder ON dbo.StockIssue (ProductionOrderId) WHERE ProductionOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockIssue_DeliveryOrder ON dbo.StockIssue (DeliveryOrderId) WHERE DeliveryOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockIssue_SparePartRequest ON dbo.StockIssue (SparePartRequestId) WHERE SparePartRequestId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockIssue_PostedBy ON dbo.StockIssue (PostedById) WHERE PostedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockIssue_StatusDocumentTypeId_StatusId ON dbo.StockIssue (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_StockIssue_IssueDate ON dbo.StockIssue (IssueDate);
GO
