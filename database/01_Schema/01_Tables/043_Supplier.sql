SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Supplier (
    Id                  BIGINT        NOT NULL IDENTITY(1,1),
    SupplierNumber      NVARCHAR(30)  NOT NULL,
    LegalName           NVARCHAR(200) NOT NULL,
    TaxNumber           NVARCHAR(50)  NULL,
    TaxStatusId         BIGINT        NULL,
    CurrencyId          BIGINT        NOT NULL,
    PaymentTermId       BIGINT        NULL,
    DefaultLeadTimeDays INT           NULL,
    IsActive            BIT           NOT NULL CONSTRAINT DF_Supplier_IsActive DEFAULT 1,
    IsSimulated         BIT           NOT NULL CONSTRAINT DF_Supplier_IsSimulated DEFAULT 0,
    IsDeleted           BIT           NOT NULL CONSTRAINT DF_Supplier_IsDeleted DEFAULT 0,
    CreatedAt           DATETIME2(3)  NOT NULL CONSTRAINT DF_Supplier_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById         BIGINT        NOT NULL,
    UpdatedAt           DATETIME2(3)  NULL,
    UpdatedById         BIGINT        NULL,
    RowVersion          ROWVERSION    NOT NULL,
    DeletedAt           DATETIME2(3)  NULL,
    DeletedById         BIGINT        NULL,

    CONSTRAINT PK_Supplier PRIMARY KEY (Id),
    CONSTRAINT FK_Supplier_TaxStatusId FOREIGN KEY (TaxStatusId) REFERENCES dbo.TaxStatus(Id),
    CONSTRAINT FK_Supplier_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_Supplier_PaymentTermId FOREIGN KEY (PaymentTermId) REFERENCES dbo.PaymentTerm(Id),
    CONSTRAINT FK_Supplier_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Supplier_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Supplier_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Supplier numbers are never reused, so this index is not filtered
CREATE UNIQUE INDEX UX_Supplier_SupplierNumber
    ON dbo.Supplier (SupplierNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Supplier_LegalName ON dbo.Supplier (LegalName);
CREATE NONCLUSTERED INDEX IX_Supplier_TaxNumber ON dbo.Supplier (TaxNumber);
CREATE NONCLUSTERED INDEX IX_Supplier_TaxStatus ON dbo.Supplier (TaxStatusId) WHERE TaxStatusId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Supplier_Currency ON dbo.Supplier (CurrencyId);
CREATE NONCLUSTERED INDEX IX_Supplier_PaymentTerm ON dbo.Supplier (PaymentTermId) WHERE PaymentTermId IS NOT NULL;
GO
