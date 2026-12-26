SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Lead_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: New, Qualified, Unqualified, Converted
-- TRIGGER: UnqualifiedReasonId is required when the status is Unqualified
CREATE TABLE dbo.Lead (
    Id                   BIGINT         NOT NULL IDENTITY(1,1),
    LeadNumber           NVARCHAR(30)   NOT NULL,
    CompanyName          NVARCHAR(200)  NOT NULL,
    ContactPerson        NVARCHAR(150)  NOT NULL,
    Email                NVARCHAR(256)  NULL,
    Phone                NVARCHAR(30)   NULL,
    SourceId             BIGINT         NOT NULL,  -- Lead source
    ProductLineId        BIGINT         NULL,      -- Product interest
    ExpectedQuantity     DECIMAL(18,3)  NULL,
    OwnerId              BIGINT         NOT NULL,  -- Sales representative
    OwningFactoryId      BIGINT         NOT NULL,  -- Creator's home factory
    StatusDocumentTypeId BIGINT         NOT NULL,
    StatusId             BIGINT         NOT NULL,
    UnqualifiedReasonId  BIGINT         NULL,      -- Required when unqualified
    Notes                NVARCHAR(1000) NULL,
    IsSimulated          BIT            NOT NULL CONSTRAINT DF_Lead_IsSimulated DEFAULT 0,
    IsDeleted            BIT            NOT NULL CONSTRAINT DF_Lead_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)   NOT NULL CONSTRAINT DF_Lead_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT         NOT NULL,
    UpdatedAt            DATETIME2(3)   NULL,
    UpdatedById          BIGINT         NULL,
    RowVersion           ROWVERSION     NOT NULL,
    DeletedAt            DATETIME2(3)   NULL,
    DeletedById          BIGINT         NULL,

    CONSTRAINT PK_Lead PRIMARY KEY (Id),
    CONSTRAINT FK_Lead_SourceId FOREIGN KEY (SourceId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_Lead_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_Lead_OwnerId FOREIGN KEY (OwnerId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Lead_OwningFactoryId FOREIGN KEY (OwningFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Lead_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Lead_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Lead_UnqualifiedReasonId FOREIGN KEY (UnqualifiedReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_Lead_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Lead_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Lead_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Lead_Number
    ON dbo.Lead (LeadNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Lead_ProductLine ON dbo.Lead (ProductLineId) WHERE ProductLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Lead_Owner ON dbo.Lead (OwnerId);
CREATE NONCLUSTERED INDEX IX_Lead_OwningFactory ON dbo.Lead (OwningFactoryId);
CREATE NONCLUSTERED INDEX IX_Lead_StatusDocumentTypeId_StatusId ON dbo.Lead (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_Lead_CompanyName ON dbo.Lead (CompanyName);
CREATE NONCLUSTERED INDEX IX_Lead_Email ON dbo.Lead (Email);
CREATE NONCLUSTERED INDEX IX_Lead_Source ON dbo.Lead (SourceId);
CREATE NONCLUSTERED INDEX IX_Lead_UnqualifiedReason ON dbo.Lead (UnqualifiedReasonId) WHERE UnqualifiedReasonId IS NOT NULL;
GO
