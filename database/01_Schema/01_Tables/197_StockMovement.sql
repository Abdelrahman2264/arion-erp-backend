SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: corrections are new movements, never updates
CREATE TABLE dbo.StockMovement (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    ItemId               BIGINT        NOT NULL,
    StockBatchId         BIGINT        NULL,
    WarehouseId          BIGINT        NOT NULL,
    StorageLocationId    BIGINT        NULL,
    FromStockStatusId    BIGINT        NULL,      -- NULL for receipts
    ToStockStatusId      BIGINT        NULL,      -- NULL for issues
    MovementType         NVARCHAR(24)  NOT NULL,
    Quantity             DECIMAL(18,3) NOT NULL,  -- Always positive; direction comes from the statuses
    UnitCostBase         DECIMAL(18,4) NOT NULL,  -- FIFO cost in base currency
    MovementAt           DATETIME2(3)  NOT NULL,
    SourceDocumentTypeId BIGINT        NOT NULL,
    SourceRecordId       BIGINT        NOT NULL,  -- Polymorphic: no FK
    JournalEntryId       BIGINT        NULL,      -- Posting created in the same transaction
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_StockMovement_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,

    CONSTRAINT PK_StockMovement PRIMARY KEY (Id),
    CONSTRAINT CK_StockMovement CHECK (Quantity > 0 AND (FromStockStatusId IS NOT NULL OR ToStockStatusId IS NOT NULL)),
    CONSTRAINT CK_StockMovement_MovementType CHECK (MovementType IN ('Receipt','QualityRelease','Quarantine','ProductionIssue','FinishedGoodsReceipt','DispatchIssue','SparePartIssue','Transfer','Adjustment','Scrap','CustomerReturn','SupplierReturn')),
    CONSTRAINT FK_StockMovement_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_StockMovement_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_StockMovement_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StockMovement_StorageLocationId FOREIGN KEY (StorageLocationId) REFERENCES dbo.StorageLocation(Id),
    CONSTRAINT FK_StockMovement_FromStockStatusId FOREIGN KEY (FromStockStatusId) REFERENCES dbo.StockStatus(Id),
    CONSTRAINT FK_StockMovement_ToStockStatusId FOREIGN KEY (ToStockStatusId) REFERENCES dbo.StockStatus(Id),
    CONSTRAINT FK_StockMovement_SourceDocumentTypeId FOREIGN KEY (SourceDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_StockMovement_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_StockMovement_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_StockMovement_Item
    ON dbo.StockMovement (ItemId, MovementAt);

CREATE INDEX IX_StockMovement_Source
    ON dbo.StockMovement (SourceDocumentTypeId, SourceRecordId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockMovement_StockBatch ON dbo.StockMovement (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockMovement_WarehouseId_MovementAt ON dbo.StockMovement (WarehouseId, MovementAt);
CREATE NONCLUSTERED INDEX IX_StockMovement_StorageLocation ON dbo.StockMovement (StorageLocationId) WHERE StorageLocationId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockMovement_JournalEntry ON dbo.StockMovement (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockMovement_FromStockStatus ON dbo.StockMovement (FromStockStatusId) WHERE FromStockStatusId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockMovement_ToStockStatus ON dbo.StockMovement (ToStockStatusId) WHERE ToStockStatusId IS NOT NULL;
GO
