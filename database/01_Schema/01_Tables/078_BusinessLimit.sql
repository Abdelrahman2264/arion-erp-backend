SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.BusinessLimit (
    Id            BIGINT        NOT NULL IDENTITY(1,1),
    Code          NVARCHAR(60)  NOT NULL,
    Name          NVARCHAR(150) NOT NULL,
    AppModuleId   BIGINT        NOT NULL,
    ValueType     NVARCHAR(10)  NOT NULL,
    NumericValue  DECIMAL(18,4) NULL,
    CurrencyId    BIGINT        NULL,
    TextValue     NVARCHAR(200) NULL,
    OwnerRoleId   BIGINT        NOT NULL,
    FactoryId     BIGINT        NULL,
    EffectiveFrom DATE          NOT NULL,
    EffectiveTo   DATE          NULL,
    IsActive      BIT           NOT NULL CONSTRAINT DF_BusinessLimit_IsActive DEFAULT 1,
    IsDeleted     BIT           NOT NULL CONSTRAINT DF_BusinessLimit_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3)  NOT NULL CONSTRAINT DF_BusinessLimit_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT        NOT NULL,
    UpdatedAt     DATETIME2(3)  NULL,
    UpdatedById   BIGINT        NULL,
    RowVersion    ROWVERSION    NOT NULL,
    DeletedAt     DATETIME2(3)  NULL,
    DeletedById   BIGINT        NULL,

    CONSTRAINT PK_BusinessLimit PRIMARY KEY (Id),
    CONSTRAINT CK_BusinessLimit_ValueType CHECK (ValueType IN ('Percent','Amount','Count','Days','Rate','Schedule','Text')),
    CONSTRAINT FK_BusinessLimit_AppModuleId FOREIGN KEY (AppModuleId) REFERENCES dbo.AppModule(Id),
    CONSTRAINT FK_BusinessLimit_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_BusinessLimit_OwnerRoleId FOREIGN KEY (OwnerRoleId) REFERENCES dbo.Role(Id),
    CONSTRAINT FK_BusinessLimit_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_BusinessLimit_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BusinessLimit_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BusinessLimit_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_BusinessLimit_Code_FactoryId_EffectiveFrom
    ON dbo.BusinessLimit (Code, FactoryId, EffectiveFrom)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_BusinessLimit_OwnerRole ON dbo.BusinessLimit (OwnerRoleId);
CREATE NONCLUSTERED INDEX IX_BusinessLimit_Factory ON dbo.BusinessLimit (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_BusinessLimit_AppModule ON dbo.BusinessLimit (AppModuleId);
CREATE NONCLUSTERED INDEX IX_BusinessLimit_Currency ON dbo.BusinessLimit (CurrencyId) WHERE CurrencyId IS NOT NULL;
GO
