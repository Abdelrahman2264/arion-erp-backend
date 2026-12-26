SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PriceList (
    Id               BIGINT        NOT NULL IDENTITY(1,1),
    Name             NVARCHAR(100) NOT NULL,
    PricesIncludeTax BIT           NOT NULL,
    IsDefault        BIT           NOT NULL,
    IsActive         BIT           NOT NULL CONSTRAINT DF_PriceList_IsActive DEFAULT 1,
    IsSimulated      BIT           NOT NULL CONSTRAINT DF_PriceList_IsSimulated DEFAULT 0,
    IsDeleted        BIT           NOT NULL CONSTRAINT DF_PriceList_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_PriceList_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT        NOT NULL,
    UpdatedAt        DATETIME2(3)  NULL,
    UpdatedById      BIGINT        NULL,
    RowVersion       ROWVERSION    NOT NULL,
    DeletedAt        DATETIME2(3)  NULL,
    DeletedById      BIGINT        NULL,

    CONSTRAINT PK_PriceList PRIMARY KEY (Id),
    CONSTRAINT FK_PriceList_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PriceList_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PriceList_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);
GO
