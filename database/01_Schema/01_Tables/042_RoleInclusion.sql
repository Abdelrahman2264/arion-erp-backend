SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.RoleInclusion (
    Id             BIGINT       NOT NULL IDENTITY(1,1),
    RoleId         BIGINT       NOT NULL,
    IncludedRoleId BIGINT       NOT NULL,
    IsDeleted      BIT          NOT NULL CONSTRAINT DF_RoleInclusion_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3) NOT NULL CONSTRAINT DF_RoleInclusion_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT       NOT NULL,
    UpdatedAt      DATETIME2(3) NULL,
    UpdatedById    BIGINT       NULL,
    RowVersion     ROWVERSION   NOT NULL,
    DeletedAt      DATETIME2(3) NULL,
    DeletedById    BIGINT       NULL,

    CONSTRAINT PK_RoleInclusion PRIMARY KEY (Id),
    CONSTRAINT CK_RoleInclusion_Self CHECK (RoleId <> IncludedRoleId),
    CONSTRAINT FK_RoleInclusion_RoleId FOREIGN KEY (RoleId) REFERENCES dbo.Role(Id),
    CONSTRAINT FK_RoleInclusion_IncludedRoleId FOREIGN KEY (IncludedRoleId) REFERENCES dbo.Role(Id),
    CONSTRAINT FK_RoleInclusion_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RoleInclusion_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RoleInclusion_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_RoleInclusion_RoleId_IncludedRoleId
    ON dbo.RoleInclusion (RoleId, IncludedRoleId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_RoleInclusion_IncludedRole ON dbo.RoleInclusion (IncludedRoleId);
GO
