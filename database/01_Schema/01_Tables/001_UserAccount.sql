SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.UserAccount (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    Username           NVARCHAR(100) NOT NULL,
    Email              NVARCHAR(256) NOT NULL,
    DisplayName        NVARCHAR(150) NOT NULL,
    AccountType        NVARCHAR(10)  NOT NULL,
    EmployeeId         BIGINT        NULL,  -- FK to Employee added later
    CustomerContactId  BIGINT        NULL,  -- FK to CustomerContact added later
    IsLocked           BIT           NOT NULL CONSTRAINT DF_UserAccount_IsLocked DEFAULT 0,
    LockedUntil        DATETIME2(3)  NULL,
    FailedLoginCount   INT           NOT NULL CONSTRAINT DF_UserAccount_Failed DEFAULT 0,
    LastLoginAt        DATETIME2(3)  NULL,
    MustChangePassword BIT           NOT NULL CONSTRAINT DF_UserAccount_MustChange DEFAULT 1,
    IsActive           BIT           NOT NULL CONSTRAINT DF_UserAccount_IsActive DEFAULT 1,
    IsSimulated        BIT           NOT NULL CONSTRAINT DF_UserAccount_IsSim DEFAULT 0,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_UserAccount_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_UserAccount_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_UserAccount PRIMARY KEY (Id),
    CONSTRAINT CK_UserAccount_Type CHECK (AccountType IN ('Employee','Customer','System')),
    CONSTRAINT FK_UserAccount_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UserAccount_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UserAccount_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id),
    -- Account type must match its link columns
    -- The system account (Id = 1) already satisfies it (both links are NULL)
    CONSTRAINT CK_UserAccount_Link CHECK (
           (AccountType = 'Employee' AND EmployeeId IS NOT NULL AND CustomerContactId IS NULL)
        OR (AccountType = 'Customer' AND CustomerContactId IS NOT NULL AND EmployeeId IS NULL)
        OR (AccountType = 'System'   AND EmployeeId IS NULL AND CustomerContactId IS NULL)
    )
);

CREATE UNIQUE INDEX UX_UserAccount_Username
    ON dbo.UserAccount (Username)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_UserAccount_Email
    ON dbo.UserAccount (Email)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_UserAccount_Employee
    ON dbo.UserAccount (EmployeeId)
    WHERE EmployeeId IS NOT NULL AND IsDeleted = 0;

CREATE UNIQUE INDEX UX_UserAccount_CustomerContact
    ON dbo.UserAccount (CustomerContactId)
    WHERE CustomerContactId IS NOT NULL AND IsDeleted = 0;

-- System account: the row references itself as its own creator
SET IDENTITY_INSERT dbo.UserAccount ON;

INSERT INTO dbo.UserAccount (Id, Username, Email, DisplayName, AccountType, MustChangePassword, CreatedById)
VALUES (1, N'system', N'system@thermotech.local', N'System', N'System', 0, 1);

SET IDENTITY_INSERT dbo.UserAccount OFF;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_UserAccount_CustomerContact ON dbo.UserAccount (CustomerContactId) WHERE CustomerContactId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_UserAccount_Employee ON dbo.UserAccount (EmployeeId) WHERE EmployeeId IS NOT NULL;
GO
