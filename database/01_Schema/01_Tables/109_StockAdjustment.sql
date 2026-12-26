SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_StockAdjustment_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Submitted, Approved, Rejected, Posted, Cancelled
CREATE TABLE dbo.StockAdjustment (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    AdjustmentNumber     NVARCHAR(30) NOT NULL,
    WarehouseId          BIGINT       NOT NULL,
    FactoryId            BIGINT       NOT NULL,
    StockCountId         BIGINT       NULL,
    ReasonId             BIGINT       NOT NULL,  -- Adjustment reason
    AdjustmentDate       DATE         NOT NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_StockAdjustment_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_StockAdjustment_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_StockAdjustment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_StockAdjustment PRIMARY KEY (Id),
    CONSTRAINT FK_StockAdjustment_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StockAdjustment_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_StockAdjustment_StockCountId FOREIGN KEY (StockCountId) REFERENCES dbo.StockCount(Id),
    CONSTRAINT FK_StockAdjustment_ReasonId FOREIGN KEY (ReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_StockAdjustment_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_StockAdjustment_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_StockAdjustment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockAdjustment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockAdjustment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StockAdjustment_Number
    ON dbo.StockAdjustment (AdjustmentNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockAdjustment_Warehouse ON dbo.StockAdjustment (WarehouseId);
CREATE NONCLUSTERED INDEX IX_StockAdjustment_Factory ON dbo.StockAdjustment (FactoryId);
CREATE NONCLUSTERED INDEX IX_StockAdjustment_StockCount ON dbo.StockAdjustment (StockCountId) WHERE StockCountId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockAdjustment_StatusDocumentTypeId_StatusId ON dbo.StockAdjustment (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_StockAdjustment_AdjustmentDate ON dbo.StockAdjustment (AdjustmentDate);
CREATE NONCLUSTERED INDEX IX_StockAdjustment_Reason ON dbo.StockAdjustment (ReasonId);
GO
