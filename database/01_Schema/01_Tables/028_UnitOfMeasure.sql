SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.UnitOfMeasure (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    Code          NVARCHAR(10) NOT NULL,
    Name          NVARCHAR(60) NOT NULL,
    Symbol        NVARCHAR(10) NULL,
    DecimalPlaces TINYINT      NOT NULL,
    IsActive      BIT          NOT NULL CONSTRAINT DF_UnitOfMeasure_IsActive DEFAULT 1,
    IsDeleted     BIT          NOT NULL CONSTRAINT DF_UnitOfMeasure_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_UnitOfMeasure_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT       NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    UpdatedById   BIGINT       NULL,
    RowVersion    ROWVERSION   NOT NULL,
    DeletedAt     DATETIME2(3) NULL,
    DeletedById   BIGINT       NULL,

    CONSTRAINT PK_UnitOfMeasure PRIMARY KEY (Id),
    CONSTRAINT FK_UnitOfMeasure_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UnitOfMeasure_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_UnitOfMeasure_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_UnitOfMeasure_Code
    ON dbo.UnitOfMeasure (Code)
    WHERE IsDeleted = 0;
GO
