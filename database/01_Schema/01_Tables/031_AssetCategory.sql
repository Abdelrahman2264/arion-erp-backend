SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.AssetCategory (
    Id                               BIGINT        NOT NULL IDENTITY(1,1),
    Code                             NVARCHAR(20)  NOT NULL,
    Name                             NVARCHAR(100) NOT NULL,
    UsefulLifeMonths                INT           NOT NULL,
    DepreciationMethod               NVARCHAR(15)  NOT NULL,
    DecliningRatePercent             DECIMAL(9,4)  NULL,
    AssetAccountId                   BIGINT        NOT NULL,
    AccumulatedDepreciationAccountId BIGINT        NOT NULL,
    DepreciationExpenseAccountId     BIGINT        NOT NULL,
    IsActive                         BIT           NOT NULL CONSTRAINT DF_AssetCategory_IsActive DEFAULT 1,
    IsSimulated                      BIT           NOT NULL CONSTRAINT DF_AssetCategory_IsSimulated DEFAULT 0,
    IsDeleted                        BIT           NOT NULL CONSTRAINT DF_AssetCategory_IsDeleted DEFAULT 0,
    CreatedAt                        DATETIME2(3)  NOT NULL CONSTRAINT DF_AssetCategory_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                      BIGINT        NOT NULL,
    UpdatedAt                        DATETIME2(3)  NULL,
    UpdatedById                      BIGINT        NULL,
    RowVersion                       ROWVERSION    NOT NULL,
    DeletedAt                        DATETIME2(3)  NULL,
    DeletedById                      BIGINT        NULL,

    CONSTRAINT PK_AssetCategory PRIMARY KEY (Id),
    CONSTRAINT CK_AssetCategory_DepreciationMethod CHECK (DepreciationMethod IN ('StraightLine','DecliningBalance')),
    CONSTRAINT FK_AssetCategory_AssetAccountId FOREIGN KEY (AssetAccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_AssetCategory_AccumulatedDepreciationAccountId FOREIGN KEY (AccumulatedDepreciationAccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_AssetCategory_DepreciationExpenseAccountId FOREIGN KEY (DepreciationExpenseAccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_AssetCategory_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AssetCategory_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AssetCategory_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AssetCategory_Code
    ON dbo.AssetCategory (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_AssetCategory_AssetAccount ON dbo.AssetCategory (AssetAccountId);
CREATE NONCLUSTERED INDEX IX_AssetCategory_AccumulatedDepreciationAccount ON dbo.AssetCategory (AccumulatedDepreciationAccountId);
CREATE NONCLUSTERED INDEX IX_AssetCategory_DepreciationExpenseAccount ON dbo.AssetCategory (DepreciationExpenseAccountId);
GO
