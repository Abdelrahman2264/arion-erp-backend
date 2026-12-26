SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ProductModel (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    ItemId          BIGINT        NOT NULL,
    ProductLineId   BIGINT        NOT NULL,
    SizeDescription NVARCHAR(100) NULL,
    WarrantyMonths  INT           NOT NULL,
    IsActive        BIT           NOT NULL CONSTRAINT DF_ProductModel_IsActive DEFAULT 1,
    IsSimulated     BIT           NOT NULL CONSTRAINT DF_ProductModel_IsSimulated DEFAULT 0,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_ProductModel_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_ProductModel_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_ProductModel PRIMARY KEY (Id),
    CONSTRAINT FK_ProductModel_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_ProductModel_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_ProductModel_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductModel_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductModel_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ProductModel_ItemId
    ON dbo.ProductModel (ItemId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ProductModel_ProductLine ON dbo.ProductModel (ProductLineId);
GO
