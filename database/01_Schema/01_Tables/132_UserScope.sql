SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.UserScope (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    UserAccountId BIGINT       NOT NULL,  -- One row per account
    GlobalRoleId  BIGINT       NULL,      -- Role used across all factories
    ScopeMode     NVARCHAR(15) NOT NULL,
    IsDeleted     BIT          NOT NULL CONSTRAINT DF_UserScope_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_UserScope_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT       NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    UpdatedById   BIGINT       NULL,
    RowVersion    ROWVERSION   NOT NULL,
    DeletedAt     DATETIME2(3) NULL,
    DeletedById   BIGINT       NULL,

    CONSTRAINT PK_UserScope PRIMARY KEY (Id),
    CONSTRAINT CK_UserScope_ScopeMode CHECK (ScopeMode IN ('OwnFactory','AllFactories')),
    CONSTRAINT CK_UserScope_Role CHECK ((ScopeMode = 'AllFactories' AND GlobalRoleId IS NOT NULL) OR ScopeMode <> 'AllFactories'),
    CONSTRAINT FK_UserScope_UserAccountId FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UserScope_GlobalRoleId FOREIGN KEY (GlobalRoleId) REFERENCES dbo.Role(Id),
    CONSTRAINT FK_UserScope_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UserScope_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UserScope_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_UserScope_Account
    ON dbo.UserScope (UserAccountId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_UserScope_GlobalRole ON dbo.UserScope (GlobalRoleId) WHERE GlobalRoleId IS NOT NULL;
GO
