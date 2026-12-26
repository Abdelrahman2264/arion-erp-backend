SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.CodeValue (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    CodeListId  BIGINT        NOT NULL,
    Code        NVARCHAR(50)  NOT NULL,
    Name        NVARCHAR(150) NOT NULL,
    SortOrder   INT           NOT NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_CodeValue_IsActive DEFAULT 1,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_CodeValue_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_CodeValue_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_CodeValue PRIMARY KEY (Id),
    CONSTRAINT FK_CodeValue_CodeListId FOREIGN KEY (CodeListId) REFERENCES dbo.CodeList(Id),
    CONSTRAINT FK_CodeValue_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CodeValue_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CodeValue_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_CodeValue_CodeListId_Code
    ON dbo.CodeValue (CodeListId, Code)
    WHERE IsDeleted = 0;
GO
