SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PriceLine (
    Id             BIGINT        NOT NULL IDENTITY(1,1),
    PriceListId    BIGINT        NOT NULL,
    ProductModelId BIGINT        NOT NULL,
    CurrencyId     BIGINT        NOT NULL,
    UnitPrice      DECIMAL(18,2) NOT NULL,
    IsDeleted      BIT           NOT NULL CONSTRAINT DF_PriceLine_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3)  NOT NULL CONSTRAINT DF_PriceLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT        NOT NULL,
    UpdatedAt      DATETIME2(3)  NULL,
    UpdatedById    BIGINT        NULL,
    RowVersion     ROWVERSION    NOT NULL,
    DeletedAt      DATETIME2(3)  NULL,
    DeletedById    BIGINT        NULL,

    CONSTRAINT PK_PriceLine PRIMARY KEY (Id),
    CONSTRAINT FK_PriceLine_PriceListId FOREIGN KEY (PriceListId) REFERENCES dbo.PriceList(Id),
    CONSTRAINT FK_PriceLine_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_PriceLine_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_PriceLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PriceLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PriceLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PriceLine_PriceListId_ProductModelId_CurrencyId
    ON dbo.PriceLine (PriceListId, ProductModelId, CurrencyId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PriceLine_ProductModel ON dbo.PriceLine (ProductModelId);
CREATE NONCLUSTERED INDEX IX_PriceLine_Currency ON dbo.PriceLine (CurrencyId);
GO
