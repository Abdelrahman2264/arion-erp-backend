SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- The approved discount ceiling is enforced from BusinessLimit by the application
CREATE TABLE dbo.QuotationLine (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    QuotationVersionId BIGINT        NOT NULL,
    [LineNo]           INT           NOT NULL,  -- LineNo is a reserved word
    ProductModelId     BIGINT        NOT NULL,
    Quantity           DECIMAL(18,3) NOT NULL,
    UnitPrice          DECIMAL(18,2) NOT NULL,
    DiscountPercent    DECIMAL(9,4)  NOT NULL CONSTRAINT DF_QuotationLine_DiscountPercent DEFAULT 0,
    LineNetAmount      DECIMAL(18,2) NOT NULL,  -- After discount
    TaxCodeId          BIGINT        NOT NULL,
    TaxRatePercent     DECIMAL(9,4)  NOT NULL,  -- Rate snapshot
    TaxAmount          DECIMAL(18,2) NOT NULL,
    LineTotal          DECIMAL(18,2) NOT NULL,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_QuotationLine_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_QuotationLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_QuotationLine PRIMARY KEY (Id),
    CONSTRAINT CK_QuotationLine_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_QuotationLine_DiscountPercent CHECK (DiscountPercent BETWEEN 0 AND 100),
    CONSTRAINT FK_QuotationLine_QuotationVersionId FOREIGN KEY (QuotationVersionId) REFERENCES dbo.QuotationVersion(Id),
    CONSTRAINT FK_QuotationLine_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_QuotationLine_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_QuotationLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_QuotationLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_QuotationLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_QuotationLine
    ON dbo.QuotationLine (QuotationVersionId, [LineNo])
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_QuotationLine_ProductModel ON dbo.QuotationLine (ProductModelId);
CREATE NONCLUSTERED INDEX IX_QuotationLine_TaxCode ON dbo.QuotationLine (TaxCodeId);
GO
