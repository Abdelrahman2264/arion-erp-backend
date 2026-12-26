SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.EventType (
    Id           BIGINT        NOT NULL IDENTITY(1,1),
    Code         NVARCHAR(80)  NOT NULL,
    Name         NVARCHAR(150) NOT NULL,
    AppModuleId  BIGINT        NOT NULL,
    IsAudited    BIT           NOT NULL,
    IsNotifiable BIT           NOT NULL,
    Description  NVARCHAR(300) NULL,
    IsActive     BIT           NOT NULL CONSTRAINT DF_EventType_IsActive DEFAULT 1,
    IsDeleted    BIT           NOT NULL CONSTRAINT DF_EventType_IsDeleted DEFAULT 0,
    CreatedAt    DATETIME2(3)  NOT NULL CONSTRAINT DF_EventType_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById  BIGINT        NOT NULL,
    UpdatedAt    DATETIME2(3)  NULL,
    UpdatedById  BIGINT        NULL,
    RowVersion   ROWVERSION    NOT NULL,
    DeletedAt    DATETIME2(3)  NULL,
    DeletedById  BIGINT        NULL,

    CONSTRAINT PK_EventType PRIMARY KEY (Id),
    CONSTRAINT FK_EventType_AppModuleId FOREIGN KEY (AppModuleId) REFERENCES dbo.AppModule(Id),
    CONSTRAINT FK_EventType_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_EventType_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_EventType_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UQ_EventType_Code
    ON dbo.EventType (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_EventType_AppModule ON dbo.EventType (AppModuleId);
GO
