SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StockLevelPolicy (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    ItemId          BIGINT        NOT NULL,
    WarehouseId     BIGINT        NOT NULL,
    ReorderLevel    DECIMAL(18,3) NOT NULL,
    ReorderQuantity DECIMAL(18,3) NULL,
    IsActive        BIT           NOT NULL CONSTRAINT DF_StockLevelPolicy_IsActive DEFAULT 1,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_StockLevelPolicy_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_StockLevelPolicy_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_StockLevelPolicy PRIMARY KEY (Id),
    CONSTRAINT CK_StockLevelPolicy_ReorderLevel CHECK (ReorderLevel >= 0),
    CONSTRAINT CK_StockLevelPolicy_ReorderQuantity CHECK (ReorderQuantity IS NULL OR ReorderQuantity > 0),
    CONSTRAINT FK_StockLevelPolicy_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_StockLevelPolicy_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StockLevelPolicy_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockLevelPolicy_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockLevelPolicy_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StockLevelPolicy
    ON dbo.StockLevelPolicy (ItemId, WarehouseId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockLevelPolicy_Warehouse ON dbo.StockLevelPolicy (WarehouseId);
GO
