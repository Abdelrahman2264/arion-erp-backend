SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.WithholdingTaxCode (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    Code                 NVARCHAR(20)  NOT NULL,
    Name                 NVARCHAR(100) NOT NULL,
    RatePercent          DECIMAL(9,4)  NOT NULL,
    AppliesTo            NVARCHAR(10)  NOT NULL,
    WithholdingAccountId BIGINT        NOT NULL,
    IsActive             BIT           NOT NULL CONSTRAINT DF_WithholdingTaxCode_IsActive DEFAULT 1,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_WithholdingTaxCode_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_WithholdingTaxCode_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_WithholdingTaxCode_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_WithholdingTaxCode PRIMARY KEY (Id),
    CONSTRAINT CK_WithholdingTaxCode_AppliesTo CHECK (AppliesTo IN ('Supplier','Customer','Both')),
    CONSTRAINT FK_WithholdingTaxCode_WithholdingAccountId FOREIGN KEY (WithholdingAccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_WithholdingTaxCode_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_WithholdingTaxCode_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_WithholdingTaxCode_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_WithholdingTaxCode_Code
    ON dbo.WithholdingTaxCode (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_WithholdingTaxCode_WithholdingAccount ON dbo.WithholdingTaxCode (WithholdingAccountId);
GO
