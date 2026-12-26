SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Only one current credential per account
CREATE TABLE dbo.Credential (
    Id            BIGINT        NOT NULL IDENTITY(1,1),
    UserAccountId BIGINT        NOT NULL,
    PasswordHash  NVARCHAR(500) NOT NULL,  -- Salted hash, never the password
    HashAlgorithm NVARCHAR(30)  NOT NULL,
    IsCurrent     BIT           NOT NULL,
    ChangedAt     DATETIME2(3)  NOT NULL,
    ExpiresAt     DATETIME2(3)  NULL,
    CreatedAt     DATETIME2(3)  NOT NULL CONSTRAINT DF_Credential_CreatedAt DEFAULT SYSUTCDATETIME(),
    UpdatedAt     DATETIME2(3)  NULL,

    CONSTRAINT PK_Credential PRIMARY KEY (Id),
    CONSTRAINT FK_Credential_UserAccountId FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Credential_Current
    ON dbo.Credential (UserAccountId)
    WHERE IsCurrent = 1;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Credential_UserAccount ON dbo.Credential (UserAccountId);
GO
