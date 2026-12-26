SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.OneTimeCode (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    UserAccountId   BIGINT        NOT NULL,
    CodeHash        NVARCHAR(200) NOT NULL,
    Purpose         NVARCHAR(20)  NOT NULL,
    Channel         NVARCHAR(10)  NOT NULL,
    ExpiresAt       DATETIME2(3)  NOT NULL,
    AttemptCount    INT           NOT NULL,
    ConsumedAt      DATETIME2(3)  NULL,
    RequestedFromIp NVARCHAR(45)  NULL,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_OneTimeCode_CreatedAt DEFAULT SYSUTCDATETIME(),
    UpdatedAt       DATETIME2(3)  NULL,

    CONSTRAINT PK_OneTimeCode PRIMARY KEY (Id),
    CONSTRAINT CK_OneTimeCode_Purpose CHECK (Purpose IN ('Login')),
    CONSTRAINT CK_OneTimeCode_Channel CHECK (Channel IN ('Email')),
    CONSTRAINT FK_OneTimeCode_UserAccountId FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_OneTimeCode_UserAccount ON dbo.OneTimeCode (UserAccountId);
CREATE NONCLUSTERED INDEX IX_OneTimeCode_ExpiresAt ON dbo.OneTimeCode (ExpiresAt);
GO
