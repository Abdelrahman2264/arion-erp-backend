SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Dashboard (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(60)  NOT NULL,
    Name        NVARCHAR(150) NOT NULL,
    RoleId      BIGINT        NOT NULL,
    SortOrder   INT           NOT NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_Dashboard_IsActive DEFAULT 1,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_Dashboard_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_Dashboard_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_Dashboard PRIMARY KEY (Id),
    CONSTRAINT FK_Dashboard_RoleId FOREIGN KEY (RoleId) REFERENCES dbo.Role(Id),
    CONSTRAINT FK_Dashboard_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Dashboard_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Dashboard_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Dashboard_RoleId_Code
    ON dbo.Dashboard (RoleId, Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Dashboard_Role ON dbo.Dashboard (RoleId);
GO
