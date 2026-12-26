SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.DocumentType (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    Code               NVARCHAR(50)  NOT NULL,
    Name               NVARCHAR(100) NOT NULL,
    AppModuleId        BIGINT        NOT NULL,
    HasStatusLifecycle BIT           NOT NULL,
    Description        NVARCHAR(300) NULL,
    IsActive           BIT           NOT NULL CONSTRAINT DF_DocumentType_IsActive DEFAULT 1,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_DocumentType_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_DocumentType_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_DocumentType PRIMARY KEY (Id),
    CONSTRAINT FK_DocumentType_AppModuleId FOREIGN KEY (AppModuleId) REFERENCES dbo.AppModule(Id),
    CONSTRAINT FK_DocumentType_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DocumentType_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DocumentType_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_DocumentType_Code
    ON dbo.DocumentType (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DocumentType_AppModule ON dbo.DocumentType (AppModuleId);
GO
