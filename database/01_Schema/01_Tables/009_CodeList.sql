SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.CodeList (
    Id           BIGINT        NOT NULL IDENTITY(1,1),
    Code         NVARCHAR(50)  NOT NULL,
    Name         NVARCHAR(100) NOT NULL,
    Description  NVARCHAR(300) NULL,
    IsSystemList BIT           NOT NULL,
    IsActive     BIT           NOT NULL CONSTRAINT DF_CodeList_IsActive DEFAULT 1,
    IsDeleted    BIT           NOT NULL CONSTRAINT DF_CodeList_IsDeleted DEFAULT 0,
    CreatedAt    DATETIME2(3)  NOT NULL CONSTRAINT DF_CodeList_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById  BIGINT        NOT NULL,
    UpdatedAt    DATETIME2(3)  NULL,
    UpdatedById  BIGINT        NULL,
    RowVersion   ROWVERSION    NOT NULL,
    DeletedAt    DATETIME2(3)  NULL,
    DeletedById  BIGINT        NULL,

    CONSTRAINT PK_CodeList PRIMARY KEY (Id),
    CONSTRAINT FK_CodeList_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CodeList_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CodeList_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_CodeList_Code
    ON dbo.CodeList (Code)
    WHERE IsDeleted = 0;
GO
