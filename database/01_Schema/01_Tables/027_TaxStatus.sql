SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TaxStatus (
    Id          BIGINT       NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(20) NOT NULL,
    Name        NVARCHAR(60) NOT NULL,
    AppliesTo   NVARCHAR(10) NOT NULL,
    IsActive    BIT          NOT NULL CONSTRAINT DF_TaxStatus_IsActive DEFAULT 1,
    IsDeleted   BIT          NOT NULL CONSTRAINT DF_TaxStatus_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3) NOT NULL CONSTRAINT DF_TaxStatus_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT       NOT NULL,
    UpdatedAt   DATETIME2(3) NULL,
    UpdatedById BIGINT       NULL,
    RowVersion  ROWVERSION   NOT NULL,
    DeletedAt   DATETIME2(3) NULL,
    DeletedById BIGINT       NULL,

    CONSTRAINT PK_TaxStatus PRIMARY KEY (Id),
    CONSTRAINT CK_TaxStatus_AppliesTo CHECK (AppliesTo IN ('Supplier','Customer','Both')),
    CONSTRAINT FK_TaxStatus_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxStatus_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxStatus_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TaxStatus_Code
    ON dbo.TaxStatus (Code)
    WHERE IsDeleted = 0;
GO
