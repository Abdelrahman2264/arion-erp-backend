SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PurchaseRequirement_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, InRequisition, Ordered, Cancelled
CREATE TABLE dbo.PurchaseRequirement (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    RequirementNumber     NVARCHAR(30)  NOT NULL,
    OriginType            NVARCHAR(12)  NOT NULL,
    MaterialRequirementId BIGINT        NULL,      -- Shortage origin
    QuarantineCaseId      BIGINT        NULL,      -- Scrap re-order origin
    ItemId                BIGINT        NOT NULL,
    Quantity              DECIMAL(18,3) NOT NULL,
    UnitOfMeasureId       BIGINT        NOT NULL,
    FactoryId             BIGINT        NOT NULL,  -- Receiving factory
    RequiredByDate        DATE          NULL,
    StatusDocumentTypeId  BIGINT        NOT NULL,
    StatusId              BIGINT        NOT NULL,
    Notes                 NVARCHAR(500) NULL,
    IsSimulated           BIT           NOT NULL CONSTRAINT DF_PurchaseRequirement_IsSimulated DEFAULT 0,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_PurchaseRequirement_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_PurchaseRequirement_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_PurchaseRequirement PRIMARY KEY (Id),
    CONSTRAINT CK_PurchaseRequirement_OriginType CHECK (OriginType IN ('Shortage','ScrapReorder')),
    CONSTRAINT CK_PurchaseRequirement_Origin CHECK (
        (OriginType = 'Shortage' AND MaterialRequirementId IS NOT NULL AND QuarantineCaseId IS NULL)
        OR (OriginType = 'ScrapReorder' AND QuarantineCaseId IS NOT NULL AND MaterialRequirementId IS NULL)),
    CONSTRAINT FK_PurchaseRequirement_MaterialRequirementId FOREIGN KEY (MaterialRequirementId) REFERENCES dbo.MaterialRequirement(Id),
    CONSTRAINT FK_PurchaseRequirement_QuarantineCaseId FOREIGN KEY (QuarantineCaseId) REFERENCES dbo.QuarantineCase(Id),
    CONSTRAINT FK_PurchaseRequirement_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_PurchaseRequirement_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_PurchaseRequirement_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_PurchaseRequirement_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PurchaseRequirement_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PurchaseRequirement_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseRequirement_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseRequirement_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PurchaseRequirement_Number
    ON dbo.PurchaseRequirement (RequirementNumber);

-- One requirement per shortage
CREATE UNIQUE INDEX UX_PurchaseRequirement_Material
    ON dbo.PurchaseRequirement (MaterialRequirementId)
    WHERE MaterialRequirementId IS NOT NULL AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PurchaseRequirement_MaterialRequirement ON dbo.PurchaseRequirement (MaterialRequirementId) WHERE MaterialRequirementId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseRequirement_QuarantineCase ON dbo.PurchaseRequirement (QuarantineCaseId) WHERE QuarantineCaseId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseRequirement_Item ON dbo.PurchaseRequirement (ItemId);
CREATE NONCLUSTERED INDEX IX_PurchaseRequirement_Factory ON dbo.PurchaseRequirement (FactoryId);
CREATE NONCLUSTERED INDEX IX_PurchaseRequirement_StatusDocumentTypeId_StatusId ON dbo.PurchaseRequirement (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_PurchaseRequirement_RequiredByDate ON dbo.PurchaseRequirement (RequiredByDate);
CREATE NONCLUSTERED INDEX IX_PurchaseRequirement_UnitOfMeasure ON dbo.PurchaseRequirement (UnitOfMeasureId);
GO
