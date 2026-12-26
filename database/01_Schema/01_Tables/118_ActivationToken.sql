SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Purged by the archive job into ActivationTokenArchive
CREATE TABLE dbo.ActivationToken (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    UserAccountId BIGINT       NOT NULL,
    TokenHash     CHAR(64)     NOT NULL,
    Purpose       NVARCHAR(15) NOT NULL,
    ExpiresAt     DATETIME2(3) NOT NULL,
    UsedAt        DATETIME2(3) NULL,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_ActivationToken_CreatedAt DEFAULT SYSUTCDATETIME(),
    UpdatedAt     DATETIME2(3) NULL,

    CONSTRAINT PK_ActivationToken PRIMARY KEY (Id),
    CONSTRAINT CK_ActivationToken_Purpose CHECK (Purpose IN ('Activation','PasswordReset')),
    CONSTRAINT FK_ActivationToken_UserAccountId FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ActivationToken_Hash
    ON dbo.ActivationToken (TokenHash);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ActivationToken_UserAccount ON dbo.ActivationToken (UserAccountId);
CREATE NONCLUSTERED INDEX IX_ActivationToken_ExpiresAt ON dbo.ActivationToken (ExpiresAt);
GO
