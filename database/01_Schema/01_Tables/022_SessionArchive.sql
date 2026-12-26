SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SessionArchive (
    Id             BIGINT        NOT NULL,
    UserAccountId  BIGINT        NOT NULL,
    Platform       NVARCHAR(10)  NOT NULL,
    DeviceInfo     NVARCHAR(300) NULL,
    IpAddress      NVARCHAR(45)  NULL,
    StartedAt      DATETIME2(3)  NOT NULL,
    LastActivityAt DATETIME2(3)  NOT NULL,
    ExpiresAt      DATETIME2(3)  NOT NULL,
    RevokedAt      DATETIME2(3)  NULL,
    RevokedReason  NVARCHAR(100) NULL,
    RevokedById    BIGINT        NULL,
    CreatedAt      DATETIME2(3)  NOT NULL,
    UpdatedAt      DATETIME2(3)  NULL,
    ArchivedAt     DATETIME2(3)  NOT NULL,

    CONSTRAINT PK_SessionArchive PRIMARY KEY(Id)
);
GO
