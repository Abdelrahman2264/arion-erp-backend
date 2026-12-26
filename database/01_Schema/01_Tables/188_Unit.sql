SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Unit_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Pending, MaterialsIssued, InAssembly, AssemblyComplete, AwaitingFinalQC, Completed
-- TRIGGER OR APPLICATION: SerialNumber must be NOT NULL once the unit has a FinishedGoodsReceiptLine (inside the receipt transaction)
-- Serial generation: ProductLine.SerialPrefix + '-' + two-digit year + '-' + six-digit running number, from the NumberSequence row for
--   document type UnitSerial, that product line and that year; allocated inside the finished-goods receipt transaction
CREATE TABLE dbo.Unit (
    Id                       BIGINT       NOT NULL IDENTITY(1,1),
    ProductionBatchId        BIGINT       NOT NULL,
    UnitSequence             INT          NOT NULL,  -- Position in the batch
    ProductModelId           BIGINT       NOT NULL,
    SerialNumber             NVARCHAR(50) NULL,      -- Barcode value like RF-26-000123, NULL until the finished-goods receipt
    ReworkCount              INT          NOT NULL,  -- Drives the rework limit
    StatusDocumentTypeId     BIGINT       NOT NULL,
    StatusId                 BIGINT       NOT NULL,  -- Production stage
    StockStatusId            BIGINT       NULL,      -- WIP, FinishedGoods, Quarantine, Scrapped; NULL before materials are issued
    CurrentWarehouseId       BIGINT       NULL,
    CurrentStorageLocationId BIGINT       NULL,
    IsDeleted                BIT          NOT NULL CONSTRAINT DF_Unit_IsDeleted DEFAULT 0,
    CreatedAt                DATETIME2(3) NOT NULL CONSTRAINT DF_Unit_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById              BIGINT       NOT NULL,
    UpdatedAt                DATETIME2(3) NULL,
    UpdatedById              BIGINT       NULL,
    RowVersion               ROWVERSION   NOT NULL,
    DeletedAt                DATETIME2(3) NULL,
    DeletedById              BIGINT       NULL,

    CONSTRAINT PK_Unit PRIMARY KEY (Id),
    CONSTRAINT CK_Unit_ReworkCount CHECK (ReworkCount >= 0),
    CONSTRAINT CK_Unit_Barcode CHECK (SerialNumber IS NULL OR SerialNumber NOT LIKE '%[^A-Z0-9-]%'),
    CONSTRAINT FK_Unit_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_Unit_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_Unit_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Unit_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Unit_StockStatusId FOREIGN KEY (StockStatusId) REFERENCES dbo.StockStatus(Id),
    CONSTRAINT FK_Unit_CurrentWarehouseId FOREIGN KEY (CurrentWarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_Unit_CurrentStorageLocationId FOREIGN KEY (CurrentStorageLocationId) REFERENCES dbo.StorageLocation(Id),
    CONSTRAINT FK_Unit_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Unit_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Unit_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Unit_Sequence
    ON dbo.Unit (ProductionBatchId, UnitSequence)
    WHERE IsDeleted = 0;

-- Filtered: a normal UNIQUE index allows only one NULL
CREATE UNIQUE INDEX UX_Unit_Serial
    ON dbo.Unit (SerialNumber)
    WHERE SerialNumber IS NOT NULL AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Unit_ProductModel ON dbo.Unit (ProductModelId);
CREATE NONCLUSTERED INDEX IX_Unit_StatusDocumentTypeId_StatusId ON dbo.Unit (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_Unit_CurrentWarehouse ON dbo.Unit (CurrentWarehouseId) WHERE CurrentWarehouseId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Unit_CurrentStorageLocation ON dbo.Unit (CurrentStorageLocationId) WHERE CurrentStorageLocationId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Unit_StockStatus ON dbo.Unit (StockStatusId) WHERE StockStatusId IS NOT NULL;
GO
