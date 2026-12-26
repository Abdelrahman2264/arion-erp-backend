SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Session (
    Id             BIGINT        NOT NULL IDENTITY(1,1),
    UserAccountId  BIGINT        NOT NULL,
    Platform       NVARCHAR(10)  NOT NULL,
    DeviceInfo     NVARCHAR(300) NULL,
    IpAddress      NVARCHAR(45)  NULL,
    StartedAt      DATETIME2(3)  NOT NULL,
    LastActivityAt DATETIME2(3)  NOT NULL,  -- Drives the inactivity timeout
    ExpiresAt      DATETIME2(3)  NOT NULL,
    RevokedAt      DATETIME2(3)  NULL,
    RevokedReason  NVARCHAR(100) NULL,      -- E.g. Logout, TokenReuse, Deactivated
    RevokedById    BIGINT        NULL,
    CreatedAt      DATETIME2(3)  NOT NULL CONSTRAINT DF_Session_CreatedAt DEFAULT SYSUTCDATETIME(),
    UpdatedAt      DATETIME2(3)  NULL,

    CONSTRAINT PK_Session PRIMARY KEY (Id),
    CONSTRAINT CK_Session_Platform CHECK (Platform IN ('Web','Mobile','Desktop','Portal')),
    CONSTRAINT FK_Session_UserAccountId FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Session_RevokedById FOREIGN KEY (RevokedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Session_UserAccount ON dbo.Session (UserAccountId);
CREATE NONCLUSTERED INDEX IX_Session_RevokedBy ON dbo.Session (RevokedById) WHERE RevokedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Session_ExpiresAt ON dbo.Session (ExpiresAt);
GO
