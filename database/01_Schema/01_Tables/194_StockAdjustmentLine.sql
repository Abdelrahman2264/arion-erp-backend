SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StockAdjustmentLine (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    StockAdjustmentId BIGINT        NOT NULL,
    ItemId            BIGINT        NOT NULL,
    StockBatchId      BIGINT        NULL,
    StockStatusId     BIGINT        NOT NULL,
    QuantityChange    DECIMAL(18,3) NOT NULL,  -- Signed
    UnitCostBase      DECIMAL(18,4) NULL,
    ValueChangeBase   DECIMAL(18,2) NULL,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_StockAdjustmentLine_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_StockAdjustmentLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_StockAdjustmentLine PRIMARY KEY (Id),
    CONSTRAINT FK_StockAdjustmentLine_StockAdjustmentId FOREIGN KEY (StockAdjustmentId) REFERENCES dbo.StockAdjustment(Id),
    CONSTRAINT FK_StockAdjustmentLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_StockAdjustmentLine_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_StockAdjustmentLine_StockStatusId FOREIGN KEY (StockStatusId) REFERENCES dbo.StockStatus(Id),
    CONSTRAINT FK_StockAdjustmentLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockAdjustmentLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockAdjustmentLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockAdjustmentLine_StockAdjustment ON dbo.StockAdjustmentLine (StockAdjustmentId);
CREATE NONCLUSTERED INDEX IX_StockAdjustmentLine_Item ON dbo.StockAdjustmentLine (ItemId);
CREATE NONCLUSTERED INDEX IX_StockAdjustmentLine_StockBatch ON dbo.StockAdjustmentLine (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockAdjustmentLine_StockStatus ON dbo.StockAdjustmentLine (StockStatusId);
GO
