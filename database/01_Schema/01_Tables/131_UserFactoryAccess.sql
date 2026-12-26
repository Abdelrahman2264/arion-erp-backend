SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.UserFactoryAccess (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    UserAccountId BIGINT       NOT NULL,
    FactoryId     BIGINT       NOT NULL,                                                      -- Factory the user can work in
    RoleId        BIGINT       NOT NULL,                                                      -- Role held in this factory
    IsDefault     BIT          NOT NULL CONSTRAINT DF_UserFactoryAccess_IsDefault DEFAULT 0,  -- Factory selected at login
    IsDeleted     BIT          NOT NULL CONSTRAINT DF_UserFactoryAccess_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_UserFactoryAccess_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT       NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    UpdatedById   BIGINT       NULL,
    RowVersion    ROWVERSION   NOT NULL,
    DeletedAt     DATETIME2(3) NULL,
    DeletedById   BIGINT       NULL,

    CONSTRAINT PK_UserFactoryAccess PRIMARY KEY (Id),
    CONSTRAINT FK_UserFactoryAccess_UserAccountId FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UserFactoryAccess_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_UserFactoryAccess_RoleId FOREIGN KEY (RoleId) REFERENCES dbo.Role(Id),
    CONSTRAINT FK_UserFactoryAccess_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UserFactoryAccess_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UserFactoryAccess_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_UserFactoryAccess
    ON dbo.UserFactoryAccess (UserAccountId, FactoryId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_UserFactoryAccess_Factory ON dbo.UserFactoryAccess (FactoryId);
CREATE NONCLUSTERED INDEX IX_UserFactoryAccess_Role ON dbo.UserFactoryAccess (RoleId);
GO
