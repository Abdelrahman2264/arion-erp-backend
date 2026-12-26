SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Department (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    FactoryId   BIGINT        NOT NULL,
    Code        NVARCHAR(20)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_Department_IsActive DEFAULT 1,
    IsSimulated BIT           NOT NULL CONSTRAINT DF_Department_IsSimulated DEFAULT 0,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_Department_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_Department_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_Department PRIMARY KEY (Id),
    CONSTRAINT FK_Department_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Department_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Department_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Department_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Department
    ON dbo.Department (FactoryId, Code)
    WHERE IsDeleted = 0;
GO
