SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SupplierItem (
    Id               BIGINT        NOT NULL IDENTITY(1,1),
    SupplierId       BIGINT        NOT NULL,
    ItemId           BIGINT        NOT NULL,
    SupplierItemCode NVARCHAR(50)  NULL,
    UnitPrice        DECIMAL(18,4) NOT NULL,
    CurrencyId       BIGINT        NOT NULL,
    LeadTimeDays     INT           NULL,
    MinOrderQuantity DECIMAL(18,3) NULL,
    IsPreferred      BIT           NOT NULL,
    IsActive         BIT           NOT NULL CONSTRAINT DF_SupplierItem_IsActive DEFAULT 1,
    IsSimulated      BIT           NOT NULL CONSTRAINT DF_SupplierItem_IsSimulated DEFAULT 0,
    IsDeleted        BIT           NOT NULL CONSTRAINT DF_SupplierItem_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_SupplierItem_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT        NOT NULL,
    UpdatedAt        DATETIME2(3)  NULL,
    UpdatedById      BIGINT        NULL,
    RowVersion       ROWVERSION    NOT NULL,
    DeletedAt        DATETIME2(3)  NULL,
    DeletedById      BIGINT        NULL,

    CONSTRAINT PK_SupplierItem PRIMARY KEY (Id),
    CONSTRAINT FK_SupplierItem_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_SupplierItem_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_SupplierItem_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_SupplierItem_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierItem_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierItem_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SupplierItem_SupplierId_ItemId
    ON dbo.SupplierItem (SupplierId, ItemId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierItem_Item ON dbo.SupplierItem (ItemId);
CREATE NONCLUSTERED INDEX IX_SupplierItem_Currency ON dbo.SupplierItem (CurrencyId);
GO
