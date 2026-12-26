SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.RiskFactor (
    Id           BIGINT        NOT NULL IDENTITY(1,1),
    RiskScoreId  BIGINT        NOT NULL,
    FactorName   NVARCHAR(100) NOT NULL,
    FactorValue  NVARCHAR(100) NULL,
    Contribution DECIMAL(9,4)  NOT NULL,
    FactorRank   TINYINT       NOT NULL,
    IsDeleted    BIT           NOT NULL CONSTRAINT DF_RiskFactor_IsDeleted DEFAULT 0,
    CreatedAt    DATETIME2(3)  NOT NULL CONSTRAINT DF_RiskFactor_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById  BIGINT        NOT NULL,
    UpdatedAt    DATETIME2(3)  NULL,
    UpdatedById  BIGINT        NULL,
    RowVersion   ROWVERSION    NOT NULL,
    DeletedAt    DATETIME2(3)  NULL,
    DeletedById  BIGINT        NULL,

    CONSTRAINT PK_RiskFactor PRIMARY KEY (Id),
    CONSTRAINT FK_RiskFactor_RiskScoreId FOREIGN KEY (RiskScoreId) REFERENCES dbo.RiskScore(Id),
    CONSTRAINT FK_RiskFactor_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RiskFactor_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RiskFactor_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_RiskFactor
    ON dbo.RiskFactor (RiskScoreId, FactorRank)
    WHERE IsDeleted = 0;
GO
