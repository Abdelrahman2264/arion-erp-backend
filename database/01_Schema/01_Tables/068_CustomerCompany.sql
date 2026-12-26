SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_CustomerCompany_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- TRIGGER: when the status is Active, TaxNumber, TaxStatusId, CurrencyId, CreditLimit and PaymentTermId must be NOT NULL
CREATE TABLE dbo.CustomerCompany (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    CustomerNumber       NVARCHAR(30)  NOT NULL,
    LegalName            NVARCHAR(200) NOT NULL,
    TradeName            NVARCHAR(200) NULL,
    TaxNumber            NVARCHAR(50)  NULL,
    TaxStatusId          BIGINT        NULL,
    CurrencyId           BIGINT        NULL,
    CreditLimit          DECIMAL(18,2) NULL,
    PaymentTermId        BIGINT        NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    Notes                NVARCHAR(500) NULL,
    IsActive             BIT           NOT NULL CONSTRAINT DF_CustomerCompany_IsActive DEFAULT 1,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_CustomerCompany_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_CustomerCompany_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_CustomerCompany_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_CustomerCompany PRIMARY KEY (Id),
    CONSTRAINT FK_CustomerCompany_TaxStatusId FOREIGN KEY (TaxStatusId) REFERENCES dbo.TaxStatus(Id),
    CONSTRAINT FK_CustomerCompany_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_CustomerCompany_PaymentTermId FOREIGN KEY (PaymentTermId) REFERENCES dbo.PaymentTerm(Id),
    CONSTRAINT FK_CustomerCompany_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_CustomerCompany_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_CustomerCompany_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerCompany_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerCompany_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_CustomerCompany_CustomerNumber
    ON dbo.CustomerCompany (CustomerNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_CustomerCompany_StatusDocumentTypeId_StatusId ON dbo.CustomerCompany (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_CustomerCompany_LegalName ON dbo.CustomerCompany (LegalName);
CREATE NONCLUSTERED INDEX IX_CustomerCompany_TradeName ON dbo.CustomerCompany (TradeName);
CREATE NONCLUSTERED INDEX IX_CustomerCompany_TaxNumber ON dbo.CustomerCompany (TaxNumber);
CREATE NONCLUSTERED INDEX IX_CustomerCompany_TaxStatus ON dbo.CustomerCompany (TaxStatusId) WHERE TaxStatusId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_CustomerCompany_Currency ON dbo.CustomerCompany (CurrencyId) WHERE CurrencyId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_CustomerCompany_PaymentTerm ON dbo.CustomerCompany (PaymentTermId) WHERE PaymentTermId IS NOT NULL;
GO
