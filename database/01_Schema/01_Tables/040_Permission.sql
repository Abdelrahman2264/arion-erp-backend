SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Permission (
    Id                         BIGINT        NOT NULL IDENTITY(1,1),
    Code                       NVARCHAR(100) NOT NULL,
    AppModuleId                BIGINT        NOT NULL,
    FunctionArea               NVARCHAR(50)  NULL,
    [Action]                   NVARCHAR(10)  NOT NULL,
    IsBusinessRecordPermission BIT           NOT NULL,
    Description                NVARCHAR(300) NULL,
    IsActive                   BIT           NOT NULL CONSTRAINT DF_Permission_IsActive DEFAULT 1,
    IsDeleted                  BIT           NOT NULL CONSTRAINT DF_Permission_IsDeleted DEFAULT 0,
    CreatedAt                  DATETIME2(3)  NOT NULL CONSTRAINT DF_Permission_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                BIGINT        NOT NULL,
    UpdatedAt                  DATETIME2(3)  NULL,
    UpdatedById                BIGINT        NULL,
    RowVersion                 ROWVERSION    NOT NULL,
    DeletedAt                  DATETIME2(3)  NULL,
    DeletedById                BIGINT        NULL,

    CONSTRAINT PK_Permission PRIMARY KEY (Id),
    CONSTRAINT CK_Permission_Action CHECK ([Action] IN ('View','Create','Edit','Approve','Delete','Configure')),
    CONSTRAINT FK_Permission_AppModuleId FOREIGN KEY (AppModuleId) REFERENCES dbo.AppModule(Id),
    CONSTRAINT FK_Permission_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Permission_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Permission_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Permission_Code
    ON dbo.Permission (Code)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_Permission_Area
    ON dbo.Permission (AppModuleId, FunctionArea, [Action])
    WHERE IsDeleted = 0;
GO
