SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.RolePermission (
    Id           BIGINT       NOT NULL IDENTITY(1,1),
    RoleId       BIGINT       NOT NULL,
    PermissionId BIGINT       NOT NULL,
    IsDeleted    BIT          NOT NULL CONSTRAINT DF_RolePermission_IsDeleted DEFAULT 0,
    CreatedAt    DATETIME2(3) NOT NULL CONSTRAINT DF_RolePermission_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById  BIGINT       NOT NULL,
    UpdatedAt    DATETIME2(3) NULL,
    UpdatedById  BIGINT       NULL,
    RowVersion   ROWVERSION   NOT NULL,
    DeletedAt    DATETIME2(3) NULL,
    DeletedById  BIGINT       NULL,

    CONSTRAINT PK_RolePermission PRIMARY KEY (Id),
    CONSTRAINT FK_RolePermission_RoleId FOREIGN KEY (RoleId) REFERENCES dbo.Role(Id),
    CONSTRAINT FK_RolePermission_PermissionId FOREIGN KEY (PermissionId) REFERENCES dbo.Permission(Id),
    CONSTRAINT FK_RolePermission_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RolePermission_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RolePermission_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_RolePermission_RoleId_PermissionId
    ON dbo.RolePermission (RoleId, PermissionId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_RolePermission_Permission ON dbo.RolePermission (PermissionId);
GO
