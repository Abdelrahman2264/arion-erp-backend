SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.AppModule (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(20)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    SortOrder   INT           NOT NULL,
    Description NVARCHAR(300) NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_AppModule_IsActive DEFAULT 1,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_AppModule_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_AppModule_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_AppModule PRIMARY KEY (Id),
    CONSTRAINT FK_AppModule_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AppModule_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AppModule_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AppModule_Code
    ON dbo.AppModule (Code)
    WHERE IsDeleted = 0;
GO
