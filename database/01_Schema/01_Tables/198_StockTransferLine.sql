SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StockTransferLine (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    StockTransferId BIGINT        NOT NULL,
    ItemId          BIGINT        NOT NULL,
    StockBatchId    BIGINT        NULL,
    StockStatusId   BIGINT        NOT NULL,
    UnitId          BIGINT        NULL,
    Quantity        DECIMAL(18,3) NOT NULL,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_StockTransferLine_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_StockTransferLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_StockTransferLine PRIMARY KEY (Id),
    CONSTRAINT FK_StockTransferLine_StockTransferId FOREIGN KEY (StockTransferId) REFERENCES dbo.StockTransfer(Id),
    CONSTRAINT FK_StockTransferLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_StockTransferLine_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_StockTransferLine_StockStatusId FOREIGN KEY (StockStatusId) REFERENCES dbo.StockStatus(Id),
    CONSTRAINT FK_StockTransferLine_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_StockTransferLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockTransferLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockTransferLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockTransferLine_StockTransfer ON dbo.StockTransferLine (StockTransferId);
CREATE NONCLUSTERED INDEX IX_StockTransferLine_Item ON dbo.StockTransferLine (ItemId);
CREATE NONCLUSTERED INDEX IX_StockTransferLine_StockBatch ON dbo.StockTransferLine (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockTransferLine_Unit ON dbo.StockTransferLine (UnitId) WHERE UnitId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockTransferLine_StockStatus ON dbo.StockTransferLine (StockStatusId);
GO
