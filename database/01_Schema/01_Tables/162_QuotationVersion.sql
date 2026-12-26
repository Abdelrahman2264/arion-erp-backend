SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.QuotationVersion (
    Id               BIGINT         NOT NULL IDENTITY(1,1),
    QuotationId      BIGINT         NOT NULL,
    VersionNo        INT            NOT NULL,
    QuotationDate    DATE           NOT NULL,
    ValidUntil       DATE           NOT NULL,
    CurrencyId       BIGINT         NOT NULL,  -- Document currency
    ExchangeRate     DECIMAL(18,8)  NOT NULL,  -- Rate on the document date
    PaymentTermId    BIGINT         NOT NULL,
    PricesIncludeTax BIT            NOT NULL,
    SubtotalAmount   DECIMAL(18,2)  NOT NULL,
    DiscountAmount   DECIMAL(18,2)  NOT NULL,
    TaxAmount        DECIMAL(18,2)  NOT NULL,
    TotalAmount      DECIMAL(18,2)  NOT NULL,  -- Document currency
    TotalAmountBase  DECIMAL(18,2)  NOT NULL,  -- Base currency
    Notes            NVARCHAR(1000) NULL,
    IsDeleted        BIT            NOT NULL CONSTRAINT DF_QuotationVersion_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)   NOT NULL CONSTRAINT DF_QuotationVersion_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT         NOT NULL,
    UpdatedAt        DATETIME2(3)   NULL,
    UpdatedById      BIGINT         NULL,
    RowVersion       ROWVERSION     NOT NULL,
    DeletedAt        DATETIME2(3)   NULL,
    DeletedById      BIGINT         NULL,

    CONSTRAINT PK_QuotationVersion PRIMARY KEY (Id),
    CONSTRAINT FK_QuotationVersion_QuotationId FOREIGN KEY (QuotationId) REFERENCES dbo.Quotation(Id),
    CONSTRAINT FK_QuotationVersion_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_QuotationVersion_PaymentTermId FOREIGN KEY (PaymentTermId) REFERENCES dbo.PaymentTerm(Id),
    CONSTRAINT FK_QuotationVersion_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_QuotationVersion_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_QuotationVersion_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_QuotationVersion
    ON dbo.QuotationVersion (QuotationId, VersionNo)
    WHERE IsDeleted = 0;

-- Not filtered: target for the composite FK from Quotation (FK_Quotation_Accepted)
CREATE UNIQUE INDEX UX_QuotationVersion_FkTarget
    ON dbo.QuotationVersion (Id, QuotationId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_QuotationVersion_Currency ON dbo.QuotationVersion (CurrencyId);
CREATE NONCLUSTERED INDEX IX_QuotationVersion_PaymentTerm ON dbo.QuotationVersion (PaymentTermId);
GO
