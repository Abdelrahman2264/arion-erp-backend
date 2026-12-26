SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ActivationTokenArchive (
    Id            BIGINT       NOT NULL,
    UserAccountId BIGINT       NOT NULL,
    TokenHash     CHAR(64)     NOT NULL,
    Purpose       NVARCHAR(15) NOT NULL,
    ExpiresAt     DATETIME2(3) NOT NULL,
    UsedAt        DATETIME2(3) NULL,
    CreatedAt     DATETIME2(3) NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    ArchivedAt    DATETIME2(3) NOT NULL CONSTRAINT DF_ActivationTokenArchive_ArchivedAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_ActivationTokenArchive PRIMARY KEY (Id)
);
GO
