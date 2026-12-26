SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TaxRate (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    TaxCodeId     BIGINT       NOT NULL,
    RatePercent   DECIMAL(9,4) NOT NULL,
    EffectiveFrom DATE         NOT NULL,
    EffectiveTo   DATE         NULL,
    IsDeleted     BIT          NOT NULL CONSTRAINT DF_TaxRate_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_TaxRate_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT       NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    UpdatedById   BIGINT       NULL,
    RowVersion    ROWVERSION   NOT NULL,
    DeletedAt     DATETIME2(3) NULL,
    DeletedById   BIGINT       NULL,

    CONSTRAINT PK_TaxRate PRIMARY KEY (Id),
    CONSTRAINT CK_TaxRate_EffectiveTo CHECK (EffectiveTo IS NULL OR EffectiveTo >= EffectiveFrom),
    CONSTRAINT FK_TaxRate_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_TaxRate_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxRate_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxRate_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TaxRate_TaxCodeId_EffectiveFrom
    ON dbo.TaxRate (TaxCodeId, EffectiveFrom)
    WHERE IsDeleted = 0;
GO
