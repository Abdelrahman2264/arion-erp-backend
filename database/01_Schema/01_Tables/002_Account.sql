SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Account (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    AccountCode     NVARCHAR(20)  NOT NULL,
    Name            NVARCHAR(150) NOT NULL,
    AccountType     NVARCHAR(10)  NOT NULL,
    NormalSide      NVARCHAR(6)   NOT NULL,
    ParentAccountId BIGINT        NULL,
    IsPostable      BIT           NOT NULL CONSTRAINT DF_Account_IsPostable DEFAULT 1,
    SystemRole      NVARCHAR(40)  NULL,
    IsActive        BIT           NOT NULL CONSTRAINT DF_Account_IsActive DEFAULT 1,
    IsSimulated     BIT           NOT NULL CONSTRAINT DF_Account_IsSimulated DEFAULT 0,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_Account_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_Account_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_Account PRIMARY KEY (Id),
    CONSTRAINT CK_Account_AccountType CHECK (AccountType IN ('Asset', 'Liability','Equity', 'Revenue','Expense')),
    CONSTRAINT CK_Account_NormalSide CHECK (NormalSide IN ('Credit','Debit')),
    CONSTRAINT FK_Account_ParentAccountId FOREIGN KEY (ParentAccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_Account_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Account_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Account_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Account_AccountCode
    ON dbo.Account (AccountCode)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_Account_SystemRole
    ON dbo.Account (SystemRole)
    WHERE SystemRole IS NOT NULL AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Account_ParentAccount ON dbo.Account (ParentAccountId) WHERE ParentAccountId IS NOT NULL;
GO
