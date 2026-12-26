SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_FinishedGoodsReceipt_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Posted, Cancelled
CREATE TABLE dbo.FinishedGoodsReceipt (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    ReceiptNumber        NVARCHAR(30) NOT NULL,
    ProductionBatchId    BIGINT       NOT NULL,
    InspectionId         BIGINT       NOT NULL,  -- Final inspection that passed the units
    WarehouseId          BIGINT       NOT NULL,
    FactoryId            BIGINT       NOT NULL,
    ReceiptDate          DATE         NOT NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_FinishedGoodsReceipt_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_FinishedGoodsReceipt_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_FinishedGoodsReceipt_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_FinishedGoodsReceipt PRIMARY KEY (Id),
    CONSTRAINT FK_FinishedGoodsReceipt_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_FinishedGoodsReceipt_InspectionId FOREIGN KEY (InspectionId) REFERENCES dbo.Inspection(Id),
    CONSTRAINT FK_FinishedGoodsReceipt_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_FinishedGoodsReceipt_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_FinishedGoodsReceipt_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_FinishedGoodsReceipt_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_FinishedGoodsReceipt_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FinishedGoodsReceipt_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FinishedGoodsReceipt_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_FinishedGoodsReceipt_Number
    ON dbo.FinishedGoodsReceipt (ReceiptNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_FinishedGoodsReceipt_ProductionBatch ON dbo.FinishedGoodsReceipt (ProductionBatchId);
CREATE NONCLUSTERED INDEX IX_FinishedGoodsReceipt_Inspection ON dbo.FinishedGoodsReceipt (InspectionId);
CREATE NONCLUSTERED INDEX IX_FinishedGoodsReceipt_Warehouse ON dbo.FinishedGoodsReceipt (WarehouseId);
CREATE NONCLUSTERED INDEX IX_FinishedGoodsReceipt_Factory ON dbo.FinishedGoodsReceipt (FactoryId);
CREATE NONCLUSTERED INDEX IX_FinishedGoodsReceipt_StatusDocumentTypeId_StatusId ON dbo.FinishedGoodsReceipt (StatusDocumentTypeId, StatusId);
GO
