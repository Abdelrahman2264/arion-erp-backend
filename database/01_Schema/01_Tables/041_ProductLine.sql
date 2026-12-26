SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ProductLine (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    ProductCategoryId BIGINT        NOT NULL,
    Code              NVARCHAR(20)  NOT NULL,
    Name              NVARCHAR(100) NOT NULL,
    SerialPrefix      NVARCHAR(6)   NOT NULL,
    IsActive          BIT           NOT NULL CONSTRAINT DF_ProductLine_IsActive DEFAULT 1,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_ProductLine_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_ProductLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_ProductLine PRIMARY KEY (Id),
    CONSTRAINT CK_ProductLine_SerialPrefix CHECK (LEN(SerialPrefix) BETWEEN 2 AND 6 AND SerialPrefix NOT LIKE '%[^A-Z]%'),
    CONSTRAINT FK_ProductLine_ProductCategoryId FOREIGN KEY (ProductCategoryId) REFERENCES dbo.ProductCategory(Id),
    CONSTRAINT FK_ProductLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ProductLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ProductLine_SerialPrefix
    ON dbo.ProductLine (SerialPrefix)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_ProductLine_Code
    ON dbo.ProductLine (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ProductLine_ProductCategory ON dbo.ProductLine (ProductCategoryId);
GO
