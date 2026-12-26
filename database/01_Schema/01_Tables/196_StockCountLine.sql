SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StockCountLine (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    StockCountId       BIGINT        NOT NULL,
    ItemId             BIGINT        NOT NULL,
    StockBatchId       BIGINT        NULL,
    StorageLocationId  BIGINT        NULL,
    StockStatusId      BIGINT        NOT NULL,
    SystemQuantity     DECIMAL(18,3) NOT NULL,
    CountedQuantity    DECIMAL(18,3) NULL,
    DifferenceQuantity AS (CountedQuantity - SystemQuantity) PERSISTED,  -- NULL until a count is entered
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_StockCountLine_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_StockCountLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_StockCountLine PRIMARY KEY (Id),
    CONSTRAINT FK_StockCountLine_StockCountId FOREIGN KEY (StockCountId) REFERENCES dbo.StockCount(Id),
    CONSTRAINT FK_StockCountLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_StockCountLine_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_StockCountLine_StorageLocationId FOREIGN KEY (StorageLocationId) REFERENCES dbo.StorageLocation(Id),
    CONSTRAINT FK_StockCountLine_StockStatusId FOREIGN KEY (StockStatusId) REFERENCES dbo.StockStatus(Id),
    CONSTRAINT FK_StockCountLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockCountLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockCountLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockCountLine_StockCount ON dbo.StockCountLine (StockCountId);
CREATE NONCLUSTERED INDEX IX_StockCountLine_Item ON dbo.StockCountLine (ItemId);
CREATE NONCLUSTERED INDEX IX_StockCountLine_StockBatch ON dbo.StockCountLine (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockCountLine_StorageLocation ON dbo.StockCountLine (StorageLocationId) WHERE StorageLocationId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockCountLine_StockStatus ON dbo.StockCountLine (StockStatusId);
GO
