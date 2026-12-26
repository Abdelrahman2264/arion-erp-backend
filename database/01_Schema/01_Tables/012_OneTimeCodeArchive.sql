SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.OneTimeCodeArchive (
    Id              BIGINT        NOT NULL,
    UserAccountId   BIGINT        NOT NULL,
    CodeHash        NVARCHAR(200) NOT NULL,
    Purpose         NVARCHAR(20)  NOT NULL,
    Channel         NVARCHAR(10)  NOT NULL,
    ExpiresAt       DATETIME2(3)  NOT NULL,
    AttemptCount    INT           NOT NULL,
    ConsumedAt      DATETIME2(3)     NULL,
    RequestedFromIp NVARCHAR(45)  NULL,
    CreatedAt       DATETIME2(3)  NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    ArchivedAt      DATETIME2(3)  NOT NULL,

    CONSTRAINT PK_OneTimeCodeArchive PRIMARY KEY(Id)
);
GO
