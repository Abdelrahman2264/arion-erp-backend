SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Bom_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- TRIGGER: IsActive = 1 exactly when the status is Active
CREATE TABLE dbo.Bom (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    ProductModelId       BIGINT        NOT NULL,
    VersionNo            INT           NOT NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    EffectiveFrom        DATE          NULL,
    Notes                NVARCHAR(500) NULL,
    IsActive             BIT           NOT NULL CONSTRAINT DF_Bom_IsActive DEFAULT 1,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_Bom_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_Bom_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_Bom_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_Bom PRIMARY KEY (Id),
    CONSTRAINT FK_Bom_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_Bom_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Bom_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Bom_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Bom_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Bom_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Bom_ProductModelId_VersionNo
    ON dbo.Bom (ProductModelId, VersionNo)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_Bom_Active
    ON dbo.Bom (ProductModelId)
    WHERE IsActive = 1 AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Bom_StatusDocumentTypeId_StatusId ON dbo.Bom (StatusDocumentTypeId, StatusId);
GO
