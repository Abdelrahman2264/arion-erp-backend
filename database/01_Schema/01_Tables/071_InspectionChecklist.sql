SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.InspectionChecklist (
    Id             BIGINT        NOT NULL IDENTITY(1,1),
    Code           NVARCHAR(30)  NOT NULL,
    Name           NVARCHAR(150) NOT NULL,
    ChecklistType  NVARCHAR(10)  NOT NULL,
    VersionNo      INT           NOT NULL,
    ItemId         BIGINT        NULL,
    ProductModelId BIGINT        NULL,
    IsActive       BIT           NOT NULL CONSTRAINT DF_InspectionChecklist_IsActive DEFAULT 1,
    IsSimulated    BIT           NOT NULL CONSTRAINT DF_InspectionChecklist_IsSimulated DEFAULT 0,
    IsDeleted      BIT           NOT NULL CONSTRAINT DF_InspectionChecklist_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3)  NOT NULL CONSTRAINT DF_InspectionChecklist_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT        NOT NULL,
    UpdatedAt      DATETIME2(3)  NULL,
    UpdatedById    BIGINT        NULL,
    RowVersion     ROWVERSION    NOT NULL,
    DeletedAt      DATETIME2(3)  NULL,
    DeletedById    BIGINT        NULL,

    CONSTRAINT PK_InspectionChecklist PRIMARY KEY (Id),
    CONSTRAINT CK_InspectionChecklist_ChecklistType CHECK (ChecklistType IN ('Incoming','Final')),
    CONSTRAINT CK_InspectionChecklist_Link CHECK ((ChecklistType = 'Incoming' AND ItemId IS NOT NULL AND ProductModelId IS NULL) OR (ChecklistType = 'Final' AND ProductModelId IS NOT NULL AND ItemId IS NULL)),
    CONSTRAINT FK_InspectionChecklist_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_InspectionChecklist_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_InspectionChecklist_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_InspectionChecklist_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_InspectionChecklist_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_InspectionChecklist_Code
    ON dbo.InspectionChecklist (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_InspectionChecklist_Item ON dbo.InspectionChecklist (ItemId) WHERE ItemId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_InspectionChecklist_ProductModel ON dbo.InspectionChecklist (ProductModelId) WHERE ProductModelId IS NOT NULL;
GO
