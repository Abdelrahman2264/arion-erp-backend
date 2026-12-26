SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TaxCategory (
    Id          BIGINT       NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(20) NOT NULL,
    Name        NVARCHAR(60) NOT NULL,
    IsActive    BIT          NOT NULL CONSTRAINT DF_TaxCategory_IsActive DEFAULT 1,
    IsDeleted   BIT          NOT NULL CONSTRAINT DF_TaxCategory_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3) NOT NULL CONSTRAINT DF_TaxCategory_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT       NOT NULL,
    UpdatedAt   DATETIME2(3) NULL,
    UpdatedById BIGINT       NULL,
    RowVersion  ROWVERSION   NOT NULL,
    DeletedAt   DATETIME2(3) NULL,
    DeletedById BIGINT       NULL,

    CONSTRAINT PK_TaxCategory PRIMARY KEY (Id),
    CONSTRAINT FK_TaxCategory_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxCategory_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxCategory_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TaxCategory_Code
    ON dbo.TaxCategory (Code)
    WHERE IsDeleted = 0;
GO
