SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_SalesOrder_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, OnHold, Confirmed, Planning, Assembly, QualityInspection, FinishedGoods, Packed, Shipped, Delivered, Invoiced, Paid, Closed, Cancelled, Returned, Credited
-- TRIGGER: ProductionFactoryId must be set once the status is past Confirmed
CREATE TABLE dbo.SalesOrder (
    Id                        BIGINT         NOT NULL IDENTITY(1,1),
    OrderNumber               NVARCHAR(30)   NOT NULL,
    CustomerCompanyId         BIGINT         NOT NULL,
    CustomerDeliveryAddressId BIGINT         NOT NULL,
    QuotationVersionId        BIGINT         NULL,      -- Source when created from a quotation
    OrderType                 NVARCHAR(12)   NOT NULL,
    SplitFromOrderId          BIGINT         NULL,
    ReplacementForReturnId    BIGINT         NULL,      -- FK to CustomerReturn added later
    SalesRepId                BIGINT         NOT NULL,
    OwningFactoryId           BIGINT         NOT NULL,  -- Creator's home factory
    ProductionFactoryId       BIGINT         NULL,      -- NULL until planning assigns it
    OrderDate                 DATE           NOT NULL,
    RequestedDeliveryDate     DATE           NULL,
    PromisedDeliveryDate      DATE           NULL,      -- Calculated by planning
    CurrencyId                BIGINT         NOT NULL,  -- Document currency
    ExchangeRate              DECIMAL(18,8)  NOT NULL,  -- Rate on the document date
    PaymentTermId             BIGINT         NOT NULL,
    PricesIncludeTax          BIT            NOT NULL,
    SubtotalAmount            DECIMAL(18,2)  NOT NULL,
    DiscountAmount            DECIMAL(18,2)  NOT NULL,
    TaxAmount                 DECIMAL(18,2)  NOT NULL,
    TotalAmount               DECIMAL(18,2)  NOT NULL,  -- Document currency
    TotalAmountBase           DECIMAL(18,2)  NOT NULL,  -- Base currency
    StatusDocumentTypeId      BIGINT         NOT NULL,
    StatusId                  BIGINT         NOT NULL,
    HoldReason                NVARCHAR(300)  NULL,
    ConfirmedAt               DATETIME2(3)   NULL,
    CancelReasonId            BIGINT         NULL,
    CancelledAt               DATETIME2(3)   NULL,
    Notes                     NVARCHAR(1000) NULL,
    IsSimulated               BIT            NOT NULL CONSTRAINT DF_SalesOrder_IsSimulated DEFAULT 0,
    IsDeleted                 BIT            NOT NULL CONSTRAINT DF_SalesOrder_IsDeleted DEFAULT 0,
    CreatedAt                 DATETIME2(3)   NOT NULL CONSTRAINT DF_SalesOrder_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById               BIGINT         NOT NULL,
    UpdatedAt                 DATETIME2(3)   NULL,
    UpdatedById               BIGINT         NULL,
    RowVersion                ROWVERSION     NOT NULL,
    DeletedAt                 DATETIME2(3)   NULL,
    DeletedById               BIGINT         NULL,

    CONSTRAINT PK_SalesOrder PRIMARY KEY (Id),
    CONSTRAINT CK_SalesOrder_Replacement CHECK (OrderType = 'Standard' OR (ReplacementForReturnId IS NOT NULL AND TotalAmount = 0)),  -- Replacement orders are zero-value
    CONSTRAINT CK_SalesOrder_Type CHECK (OrderType IN ('Standard','Replacement') AND (SplitFromOrderId IS NULL OR SplitFromOrderId <> Id)),
    CONSTRAINT FK_SalesOrder_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_SalesOrder_CustomerDeliveryAddressId FOREIGN KEY (CustomerDeliveryAddressId) REFERENCES dbo.CustomerDeliveryAddress(Id),
    CONSTRAINT FK_SalesOrder_QuotationVersionId FOREIGN KEY (QuotationVersionId) REFERENCES dbo.QuotationVersion(Id),
    CONSTRAINT FK_SalesOrder_SplitFromOrderId FOREIGN KEY (SplitFromOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_SalesOrder_SalesRepId FOREIGN KEY (SalesRepId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesOrder_OwningFactoryId FOREIGN KEY (OwningFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_SalesOrder_ProductionFactoryId FOREIGN KEY (ProductionFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_SalesOrder_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_SalesOrder_PaymentTermId FOREIGN KEY (PaymentTermId) REFERENCES dbo.PaymentTerm(Id),
    CONSTRAINT FK_SalesOrder_CancelReasonId FOREIGN KEY (CancelReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_SalesOrder_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_SalesOrder_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_SalesOrder_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesOrder_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesOrder_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SalesOrder_Number
    ON dbo.SalesOrder (OrderNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SalesOrder_CustomerCompanyId_OrderDate ON dbo.SalesOrder (CustomerCompanyId, OrderDate);
CREATE NONCLUSTERED INDEX IX_SalesOrder_CustomerDeliveryAddress ON dbo.SalesOrder (CustomerDeliveryAddressId);
CREATE NONCLUSTERED INDEX IX_SalesOrder_QuotationVersion ON dbo.SalesOrder (QuotationVersionId) WHERE QuotationVersionId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesOrder_SplitFromOrder ON dbo.SalesOrder (SplitFromOrderId) WHERE SplitFromOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesOrder_SalesRep ON dbo.SalesOrder (SalesRepId);
CREATE NONCLUSTERED INDEX IX_SalesOrder_OwningFactory ON dbo.SalesOrder (OwningFactoryId);
CREATE NONCLUSTERED INDEX IX_SalesOrder_ProductionFactory ON dbo.SalesOrder (ProductionFactoryId) WHERE ProductionFactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesOrder_StatusDocumentTypeId_StatusId ON dbo.SalesOrder (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_SalesOrder_ReplacementForReturn ON dbo.SalesOrder (ReplacementForReturnId) WHERE ReplacementForReturnId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesOrder_OrderDate ON dbo.SalesOrder (OrderDate);
CREATE NONCLUSTERED INDEX IX_SalesOrder_RequestedDeliveryDate ON dbo.SalesOrder (RequestedDeliveryDate);
CREATE NONCLUSTERED INDEX IX_SalesOrder_Currency ON dbo.SalesOrder (CurrencyId);
CREATE NONCLUSTERED INDEX IX_SalesOrder_PaymentTerm ON dbo.SalesOrder (PaymentTermId);
CREATE NONCLUSTERED INDEX IX_SalesOrder_CancelReason ON dbo.SalesOrder (CancelReasonId) WHERE CancelReasonId IS NOT NULL;
GO
