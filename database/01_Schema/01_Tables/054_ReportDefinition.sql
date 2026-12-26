SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ReportDefinition (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    Code                 NVARCHAR(60)  NOT NULL,
    Name                 NVARCHAR(150) NOT NULL,
    AppModuleId          BIGINT        NOT NULL,
    ReportKind           NVARCHAR(9)   NOT NULL,
    RequiredPermissionId BIGINT        NOT NULL,
    QueryKey             NVARCHAR(100) NOT NULL,
    AllowsExcel          BIT           NOT NULL,
    AllowsCsv            BIT           NOT NULL,
    AllowsPdf            BIT           NOT NULL,
    IsStandardSet        BIT           NOT NULL,
    Description          NVARCHAR(300) NULL,
    IsActive             BIT           NOT NULL CONSTRAINT DF_ReportDefinition_IsActive DEFAULT 1,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_ReportDefinition_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_ReportDefinition_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_ReportDefinition PRIMARY KEY (Id),
    CONSTRAINT CK_ReportDefinition_ReportKind CHECK (ReportKind IN ('List','Standard','Statement','Dashboard')),
    CONSTRAINT FK_ReportDefinition_AppModuleId FOREIGN KEY (AppModuleId) REFERENCES dbo.AppModule(Id),
    CONSTRAINT FK_ReportDefinition_RequiredPermissionId FOREIGN KEY (RequiredPermissionId) REFERENCES dbo.Permission(Id),
    CONSTRAINT FK_ReportDefinition_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReportDefinition_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReportDefinition_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ReportDefinition_Code
    ON dbo.ReportDefinition (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ReportDefinition_AppModule ON dbo.ReportDefinition (AppModuleId);
CREATE NONCLUSTERED INDEX IX_ReportDefinition_RequiredPermission ON dbo.ReportDefinition (RequiredPermissionId);
GO
