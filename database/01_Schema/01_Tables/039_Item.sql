SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Item (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    ItemCode        NVARCHAR(40)  NOT NULL,
    Name            NVARCHAR(200) NOT NULL,
    ItemType        NVARCHAR(15)  NOT NULL,
    UnitOfMeasureId BIGINT        NOT NULL,
    IsBatchTracked  BIT           NOT NULL,
    IsSerialTracked BIT           NOT NULL,
    TaxCategoryId   BIGINT        NULL,
    Description     NVARCHAR(500) NULL,
    IsActive        BIT           NOT NULL CONSTRAINT DF_Item_IsActive DEFAULT 1,
    IsSimulated     BIT           NOT NULL CONSTRAINT DF_Item_IsSimulated DEFAULT 0,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_Item_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_Item_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_Item PRIMARY KEY (Id),
    CONSTRAINT CK_Item_ItemCode CHECK (ItemCode NOT LIKE '%[^A-Z0-9-]%'),
    CONSTRAINT CK_Item_ItemType CHECK (ItemType IN ('RawMaterial','WorkInProgress','FinishedGood')),
    CONSTRAINT FK_Item_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_Item_TaxCategoryId FOREIGN KEY (TaxCategoryId) REFERENCES dbo.TaxCategory(Id),
    CONSTRAINT FK_Item_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Item_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Item_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Item_ItemCode
    ON dbo.Item (ItemCode)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Item_Name ON dbo.Item (Name);
CREATE NONCLUSTERED INDEX IX_Item_UnitOfMeasure ON dbo.Item (UnitOfMeasureId);
CREATE NONCLUSTERED INDEX IX_Item_TaxCategory ON dbo.Item (TaxCategoryId) WHERE TaxCategoryId IS NOT NULL;
GO
