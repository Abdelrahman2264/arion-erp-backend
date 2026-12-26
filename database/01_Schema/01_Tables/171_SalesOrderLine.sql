SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SalesOrderLine (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    SalesOrderId          BIGINT        NOT NULL,
    [LineNo]              INT           NOT NULL,  -- LineNo is a reserved word
    ProductModelId        BIGINT        NOT NULL,
    QuotationLineId       BIGINT        NULL,
    Quantity              DECIMAL(18,3) NOT NULL,
    UnitPrice             DECIMAL(18,2) NOT NULL,
    DiscountPercent       DECIMAL(9,4)  NOT NULL,
    LineNetAmount         DECIMAL(18,2) NOT NULL,
    TaxCodeId             BIGINT        NOT NULL,
    TaxRatePercent        DECIMAL(9,4)  NOT NULL,
    TaxAmount             DECIMAL(18,2) NOT NULL,
    LineTotal             DECIMAL(18,2) NOT NULL,
    RequestedDeliveryDate DATE          NULL,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_SalesOrderLine_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_SalesOrderLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_SalesOrderLine PRIMARY KEY (Id),
    CONSTRAINT CK_SalesOrderLine_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_SalesOrderLine_DiscountPercent CHECK (DiscountPercent BETWEEN 0 AND 100),
    CONSTRAINT FK_SalesOrderLine_SalesOrderId FOREIGN KEY (SalesOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_SalesOrderLine_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_SalesOrderLine_QuotationLineId FOREIGN KEY (QuotationLineId) REFERENCES dbo.QuotationLine(Id),
    CONSTRAINT FK_SalesOrderLine_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_SalesOrderLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesOrderLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesOrderLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SalesOrderLine
    ON dbo.SalesOrderLine (SalesOrderId, [LineNo])
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SalesOrderLine_ProductModel ON dbo.SalesOrderLine (ProductModelId);
CREATE NONCLUSTERED INDEX IX_SalesOrderLine_QuotationLine ON dbo.SalesOrderLine (QuotationLineId) WHERE QuotationLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesOrderLine_TaxCode ON dbo.SalesOrderLine (TaxCodeId);
GO
