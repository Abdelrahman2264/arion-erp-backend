SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StatusDefinition (
    Id             BIGINT        NOT NULL IDENTITY(1,1),
    DocumentTypeId BIGINT        NOT NULL,
    Code           NVARCHAR(40)  NOT NULL,
    Name           NVARCHAR(100) NOT NULL,
    SortOrder      INT           NOT NULL,
    IsInitial      BIT           NOT NULL,
    IsTerminal     BIT           NOT NULL,
    Description    NVARCHAR(300) NULL,
    IsActive       BIT           NOT NULL CONSTRAINT DF_StatusDefinition_IsActive DEFAULT 1,
    IsDeleted      BIT           NOT NULL CONSTRAINT DF_StatusDefinition_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3)  NOT NULL CONSTRAINT DF_StatusDefinition_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT        NOT NULL,
    UpdatedAt      DATETIME2(3)  NULL,
    UpdatedById    BIGINT        NULL,
    RowVersion     ROWVERSION    NOT NULL,
    DeletedAt      DATETIME2(3)  NULL,
    DeletedById    BIGINT        NULL,

    CONSTRAINT PK_StatusDefinition PRIMARY KEY (Id),
    CONSTRAINT FK_StatusDefinition_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_StatusDefinition_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatusDefinition_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatusDefinition_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StatusDefinition_DocumentTypeId_Code
    ON dbo.StatusDefinition (DocumentTypeId, Code)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_StatusDefinition_Initial
    ON dbo.StatusDefinition (DocumentTypeId)
    WHERE IsInitial = 1 AND IsDeleted = 0;

CREATE UNIQUE INDEX UX_StatusDefinition_DocumentTypeId_Id
    ON dbo.StatusDefinition (DocumentTypeId, Id);
GO
