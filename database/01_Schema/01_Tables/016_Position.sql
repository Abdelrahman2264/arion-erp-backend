SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Position (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(30)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_Position_IsActive DEFAULT 1,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_Position_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_Position_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_Position PRIMARY KEY (Id),
    CONSTRAINT FK_Position_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Position_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Position_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Position_Code
    ON dbo.Position (Code)
    WHERE IsDeleted = 0;
GO
