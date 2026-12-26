SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Currency (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    Code          CHAR(3)      NOT NULL,
    Name          NVARCHAR(60) NOT NULL,
    Symbol        NVARCHAR(5)  NOT NULL,
    DecimalPlaces TINYINT      NOT NULL,
    IsBase        BIT          NOT NULL,
    IsActive      BIT          NOT NULL CONSTRAINT DF_Currency_IsActive DEFAULT 1,
    IsDeleted     BIT          NOT NULL CONSTRAINT DF_Currency_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_Currency_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT       NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    UpdatedById   BIGINT       NULL,
    RowVersion    ROWVERSION   NOT NULL,
    DeletedAt     DATETIME2(3) NULL,
    DeletedById   BIGINT       NULL,

    CONSTRAINT PK_Currency PRIMARY KEY (Id),
    CONSTRAINT FK_Currency_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Currency_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Currency_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Currency_Code
    ON dbo.Currency (Code)
    WHERE IsDeleted = 0;

-- Exactly one base currency (at most one here; the seed or application sets it)
CREATE UNIQUE INDEX UX_Currency_Base
    ON dbo.Currency (IsBase)
    WHERE IsBase = 1 AND IsDeleted = 0;
GO
