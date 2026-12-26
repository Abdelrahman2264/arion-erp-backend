SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_FixedAsset_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Active, FullyDepreciated, Disposed, Rejected
CREATE TABLE dbo.FixedAsset (
    Id                           BIGINT        NOT NULL IDENTITY(1,1),
    AssetNumber                  NVARCHAR(30)  NOT NULL,
    Name                         NVARCHAR(200) NOT NULL,
    AssetCategoryId              BIGINT        NOT NULL,
    FactoryId                    BIGINT        NOT NULL,
    CostCenterId                 BIGINT        NOT NULL,
    CapitalizationType           NVARCHAR(8)   NOT NULL,
    SupplierInvoiceLineId        BIGINT        NULL,
    AcquisitionDate              DATE          NOT NULL,
    DepreciationStartDate        DATE          NOT NULL,
    CostBase                     DECIMAL(18,2) NOT NULL,
    SalvageValue                 DECIMAL(18,2) NOT NULL,
    UsefulLifeMonths             INT           NOT NULL,  -- Copied from the category; may differ
    DepreciationMethod           NVARCHAR(15)  NOT NULL,
    AccumulatedDepreciationBase  DECIMAL(18,2) NOT NULL,  -- Maintained by depreciation runs
    NetBookValueBase             AS (CostBase - AccumulatedDepreciationBase) PERSISTED,
    CapitalizationJournalEntryId BIGINT        NULL,
    StatusDocumentTypeId         BIGINT        NOT NULL,
    StatusId                     BIGINT        NOT NULL,
    IsSimulated                  BIT           NOT NULL CONSTRAINT DF_FixedAsset_IsSimulated DEFAULT 0,
    IsDeleted                    BIT           NOT NULL CONSTRAINT DF_FixedAsset_IsDeleted DEFAULT 0,
    CreatedAt                    DATETIME2(3)  NOT NULL CONSTRAINT DF_FixedAsset_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                  BIGINT        NOT NULL,
    UpdatedAt                    DATETIME2(3)  NULL,
    UpdatedById                  BIGINT        NULL,
    RowVersion                   ROWVERSION    NOT NULL,
    DeletedAt                    DATETIME2(3)  NULL,
    DeletedById                  BIGINT        NULL,

    CONSTRAINT PK_FixedAsset PRIMARY KEY (Id),
    CONSTRAINT CK_FixedAsset CHECK (
        CostBase > 0
        AND SalvageValue BETWEEN 0 AND CostBase
        AND AccumulatedDepreciationBase BETWEEN 0 AND CostBase - SalvageValue
        AND ((CapitalizationType = 'Invoice' AND SupplierInvoiceLineId IS NOT NULL) OR CapitalizationType = 'Manual')),
    CONSTRAINT CK_FixedAsset_CapitalizationType CHECK (CapitalizationType IN ('Invoice','Manual')),
    CONSTRAINT CK_FixedAsset_DepreciationMethod CHECK (DepreciationMethod IN ('StraightLine','DecliningBalance')),
    CONSTRAINT FK_FixedAsset_AssetCategoryId FOREIGN KEY (AssetCategoryId) REFERENCES dbo.AssetCategory(Id),
    CONSTRAINT FK_FixedAsset_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_FixedAsset_CostCenterId FOREIGN KEY (CostCenterId) REFERENCES dbo.CostCenter(Id),
    CONSTRAINT FK_FixedAsset_SupplierInvoiceLineId FOREIGN KEY (SupplierInvoiceLineId) REFERENCES dbo.SupplierInvoiceLine(Id),
    CONSTRAINT FK_FixedAsset_CapitalizationJournalEntryId FOREIGN KEY (CapitalizationJournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_FixedAsset_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_FixedAsset_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_FixedAsset_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FixedAsset_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FixedAsset_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_FixedAsset_Number
    ON dbo.FixedAsset (AssetNumber);

CREATE UNIQUE INDEX UX_FixedAsset_InvoiceLine
    ON dbo.FixedAsset (SupplierInvoiceLineId)
    WHERE SupplierInvoiceLineId IS NOT NULL AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_FixedAsset_AssetCategory ON dbo.FixedAsset (AssetCategoryId);
CREATE NONCLUSTERED INDEX IX_FixedAsset_Factory ON dbo.FixedAsset (FactoryId);
CREATE NONCLUSTERED INDEX IX_FixedAsset_CostCenter ON dbo.FixedAsset (CostCenterId);
CREATE NONCLUSTERED INDEX IX_FixedAsset_SupplierInvoiceLine ON dbo.FixedAsset (SupplierInvoiceLineId) WHERE SupplierInvoiceLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FixedAsset_CapitalizationJournalEntry ON dbo.FixedAsset (CapitalizationJournalEntryId) WHERE CapitalizationJournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_FixedAsset_StatusDocumentTypeId_StatusId ON dbo.FixedAsset (StatusDocumentTypeId, StatusId);
GO
