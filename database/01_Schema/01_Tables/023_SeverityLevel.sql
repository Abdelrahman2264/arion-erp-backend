SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SeverityLevel (
    Id          BIGINT       NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(20) NOT NULL,
    Name        NVARCHAR(60) NOT NULL,
    Rank        INT          NOT NULL,
    IsActive    BIT          NOT NULL CONSTRAINT DF_SeverityLevel_IsActive DEFAULT 1,
    IsDeleted   BIT          NOT NULL CONSTRAINT DF_SeverityLevel_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3) NOT NULL CONSTRAINT DF_SeverityLevel_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT       NOT NULL,
    UpdatedAt   DATETIME2(3) NULL,
    UpdatedById BIGINT       NULL,
    RowVersion  ROWVERSION   NOT NULL,
    DeletedAt   DATETIME2(3) NULL,
    DeletedById BIGINT       NULL,

    CONSTRAINT PK_SeverityLevel PRIMARY KEY (Id),
    CONSTRAINT FK_SeverityLevel_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SeverityLevel_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SeverityLevel_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SeverityLevel_Code
    ON dbo.SeverityLevel (Code)
    WHERE IsDeleted = 0;
GO
