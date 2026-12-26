SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PurchaseSuggestion_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Suggested, Actioned, Dismissed
CREATE TABLE dbo.PurchaseSuggestion (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    ItemId                BIGINT        NOT NULL,
    FactoryId             BIGINT        NOT NULL,
    PeriodStart           DATE          NOT NULL,
    PeriodEnd             DATE          NOT NULL,
    ForecastValueId       BIGINT        NULL,
    ForecastQuantity      DECIMAL(18,3) NOT NULL,
    StockQuantity         DECIMAL(18,3) NOT NULL,
    OpenPoQuantity        DECIMAL(18,3) NOT NULL,
    SuggestedQuantity     DECIMAL(18,3) NOT NULL,
    UnitOfMeasureId       BIGINT        NOT NULL,
    StatusDocumentTypeId  BIGINT        NOT NULL,
    StatusId              BIGINT        NOT NULL,
    PurchaseRequirementId BIGINT        NULL,  -- Set when actioned
    IsSimulated           BIT           NOT NULL CONSTRAINT DF_PurchaseSuggestion_IsSimulated DEFAULT 0,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_PurchaseSuggestion_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_PurchaseSuggestion_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_PurchaseSuggestion PRIMARY KEY (Id),
    CONSTRAINT FK_PurchaseSuggestion_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_PurchaseSuggestion_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_PurchaseSuggestion_ForecastValueId FOREIGN KEY (ForecastValueId) REFERENCES dbo.ForecastValue(Id),
    CONSTRAINT FK_PurchaseSuggestion_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_PurchaseSuggestion_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PurchaseSuggestion_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PurchaseSuggestion_PurchaseRequirementId FOREIGN KEY (PurchaseRequirementId) REFERENCES dbo.PurchaseRequirement(Id),
    CONSTRAINT FK_PurchaseSuggestion_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseSuggestion_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseSuggestion_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PurchaseSuggestion_Item ON dbo.PurchaseSuggestion (ItemId);
CREATE NONCLUSTERED INDEX IX_PurchaseSuggestion_Factory ON dbo.PurchaseSuggestion (FactoryId);
CREATE NONCLUSTERED INDEX IX_PurchaseSuggestion_ForecastValue ON dbo.PurchaseSuggestion (ForecastValueId) WHERE ForecastValueId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseSuggestion_StatusDocumentTypeId_StatusId ON dbo.PurchaseSuggestion (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_PurchaseSuggestion_PurchaseRequirement ON dbo.PurchaseSuggestion (PurchaseRequirementId) WHERE PurchaseRequirementId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseSuggestion_UnitOfMeasure ON dbo.PurchaseSuggestion (UnitOfMeasureId);
GO
