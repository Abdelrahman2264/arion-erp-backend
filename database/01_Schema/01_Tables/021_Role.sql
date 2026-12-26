SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Role (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    Code            NVARCHAR(50)  NOT NULL,
    Name            NVARCHAR(100) NOT NULL,
    Description     NVARCHAR(500) NULL,
    Platform        NVARCHAR(10)  NOT NULL,
    IsSystemDefault BIT           NOT NULL,
    IsManagerRole   BIT           NOT NULL,
    SortOrder       INT           NOT NULL,
    IsActive        BIT           NOT NULL CONSTRAINT DF_Role_IsActive DEFAULT 1,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_Role_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_Role_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_Role PRIMARY KEY (Id),
    CONSTRAINT CK_Role_Platform CHECK (Platform IN ('Flutter','Web','Portal','All')),
    CONSTRAINT FK_Role_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Role_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Role_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Role_Code
    ON dbo.Role (Code)
    WHERE IsDeleted = 0;
GO
