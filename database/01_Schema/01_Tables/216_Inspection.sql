SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Inspection_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Pending, InProgress, Completed, Cancelled
CREATE TABLE dbo.Inspection (
    Id                    BIGINT         NOT NULL IDENTITY(1,1),
    InspectionNumber      NVARCHAR(30)   NOT NULL,
    InspectionType        NVARCHAR(10)   NOT NULL,
    InspectionChecklistId BIGINT         NOT NULL,
    GoodsReceiptLineId    BIGINT         NULL,      -- Incoming only
    ProductionBatchId     BIGINT         NULL,      -- Final only
    ReturnReceiptId       BIGINT         NULL,      -- Return only
    FactoryId             BIGINT         NOT NULL,
    InspectorId           BIGINT         NOT NULL,  -- QC inspector
    InspectionDate        DATETIME2(3)   NOT NULL,
    CompletedAt           DATETIME2(3)   NULL,
    OverallResult         NVARCHAR(7)    NULL,
    PreviousInspectionId  BIGINT         NULL,      -- Set on re-inspection after rework
    StatusDocumentTypeId  BIGINT         NOT NULL,
    StatusId              BIGINT         NOT NULL,
    Notes                 NVARCHAR(1000) NULL,
    IsSimulated           BIT            NOT NULL CONSTRAINT DF_Inspection_IsSimulated DEFAULT 0,
    IsDeleted             BIT            NOT NULL CONSTRAINT DF_Inspection_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)   NOT NULL CONSTRAINT DF_Inspection_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT         NOT NULL,
    UpdatedAt             DATETIME2(3)   NULL,
    UpdatedById           BIGINT         NULL,
    RowVersion            ROWVERSION     NOT NULL,
    DeletedAt             DATETIME2(3)   NULL,
    DeletedById           BIGINT         NULL,

    CONSTRAINT PK_Inspection PRIMARY KEY (Id),
    CONSTRAINT CK_Inspection_InspectionType CHECK (InspectionType IN ('Incoming','Final','Return')),
    CONSTRAINT CK_Inspection_OverallResult CHECK (OverallResult IS NULL OR OverallResult IN ('Pass','Fail','Partial')),
    CONSTRAINT CK_Inspection_Subject CHECK (
        (InspectionType = 'Incoming' AND GoodsReceiptLineId IS NOT NULL AND ProductionBatchId IS NULL AND ReturnReceiptId IS NULL)
        OR (InspectionType = 'Final' AND ProductionBatchId IS NOT NULL AND GoodsReceiptLineId IS NULL AND ReturnReceiptId IS NULL)
        OR (InspectionType = 'Return' AND ReturnReceiptId IS NOT NULL AND GoodsReceiptLineId IS NULL AND ProductionBatchId IS NULL)),
    CONSTRAINT FK_Inspection_InspectionChecklistId FOREIGN KEY (InspectionChecklistId) REFERENCES dbo.InspectionChecklist(Id),
    CONSTRAINT FK_Inspection_GoodsReceiptLineId FOREIGN KEY (GoodsReceiptLineId) REFERENCES dbo.GoodsReceiptLine(Id),
    CONSTRAINT FK_Inspection_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_Inspection_ReturnReceiptId FOREIGN KEY (ReturnReceiptId) REFERENCES dbo.ReturnReceipt(Id),
    CONSTRAINT FK_Inspection_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Inspection_InspectorId FOREIGN KEY (InspectorId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Inspection_PreviousInspectionId FOREIGN KEY (PreviousInspectionId) REFERENCES dbo.Inspection(Id),
    CONSTRAINT FK_Inspection_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Inspection_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Inspection_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Inspection_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Inspection_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Inspection_Number
    ON dbo.Inspection (InspectionNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Inspection_InspectionChecklist ON dbo.Inspection (InspectionChecklistId);
CREATE NONCLUSTERED INDEX IX_Inspection_GoodsReceiptLine ON dbo.Inspection (GoodsReceiptLineId) WHERE GoodsReceiptLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Inspection_ProductionBatch ON dbo.Inspection (ProductionBatchId) WHERE ProductionBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Inspection_ReturnReceipt ON dbo.Inspection (ReturnReceiptId) WHERE ReturnReceiptId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Inspection_Factory ON dbo.Inspection (FactoryId);
CREATE NONCLUSTERED INDEX IX_Inspection_Inspector ON dbo.Inspection (InspectorId);
CREATE NONCLUSTERED INDEX IX_Inspection_PreviousInspection ON dbo.Inspection (PreviousInspectionId) WHERE PreviousInspectionId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Inspection_StatusDocumentTypeId_StatusId ON dbo.Inspection (StatusDocumentTypeId, StatusId);
GO
