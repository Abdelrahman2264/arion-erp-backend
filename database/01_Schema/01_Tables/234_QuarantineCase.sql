SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_QuarantineCase_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, DispositionDecided, Closed
CREATE TABLE dbo.QuarantineCase (
    Id                     BIGINT        NOT NULL IDENTITY(1,1),
    CaseNumber             NVARCHAR(30)  NOT NULL,
    SourceType             NVARCHAR(16)  NOT NULL,
    NonConformanceReportId BIGINT        NULL,
    ReturnReceiptLineId    BIGINT        NULL,
    ItemId                 BIGINT        NOT NULL,
    StockBatchId           BIGINT        NULL,
    UnitId                 BIGINT        NULL,
    WarehouseId            BIGINT        NOT NULL,
    FactoryId              BIGINT        NOT NULL,
    Quantity               DECIMAL(18,3) NOT NULL,
    StatusDocumentTypeId   BIGINT        NOT NULL,
    StatusId               BIGINT        NOT NULL,
    ExecutedDispositionId  BIGINT        NULL,  -- Release, AcceptWithDeviation, Rework, ReturnToSupplier, Scrap, Restock
    ScrapValueBase         DECIMAL(18,2) NULL,  -- Sent to finance
    IsSimulated            BIT           NOT NULL CONSTRAINT DF_QuarantineCase_IsSimulated DEFAULT 0,
    IsDeleted              BIT           NOT NULL CONSTRAINT DF_QuarantineCase_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3)  NOT NULL CONSTRAINT DF_QuarantineCase_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT        NOT NULL,
    UpdatedAt              DATETIME2(3)  NULL,
    UpdatedById            BIGINT        NULL,
    RowVersion             ROWVERSION    NOT NULL,
    DeletedAt              DATETIME2(3)  NULL,
    DeletedById            BIGINT        NULL,

    CONSTRAINT PK_QuarantineCase PRIMARY KEY (Id),
    CONSTRAINT CK_Quarantine_Source CHECK (SourceType IN ('FailedInspection','CustomerReturn','Other') AND Quantity > 0),
    CONSTRAINT FK_QuarantineCase_NonConformanceReportId FOREIGN KEY (NonConformanceReportId) REFERENCES dbo.NonConformanceReport(Id),
    CONSTRAINT FK_QuarantineCase_ReturnReceiptLineId FOREIGN KEY (ReturnReceiptLineId) REFERENCES dbo.ReturnReceiptLine(Id),
    CONSTRAINT FK_QuarantineCase_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_QuarantineCase_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_QuarantineCase_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_QuarantineCase_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_QuarantineCase_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_QuarantineCase_ExecutedDispositionId FOREIGN KEY (ExecutedDispositionId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_QuarantineCase_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_QuarantineCase_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_QuarantineCase_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_QuarantineCase_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_QuarantineCase_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_QuarantineCase_Number
    ON dbo.QuarantineCase (CaseNumber);

-- One case per report
CREATE UNIQUE INDEX UX_Quarantine_NCR
    ON dbo.QuarantineCase (NonConformanceReportId)
    WHERE NonConformanceReportId IS NOT NULL AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_QuarantineCase_NonConformanceReport ON dbo.QuarantineCase (NonConformanceReportId) WHERE NonConformanceReportId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_QuarantineCase_ReturnReceiptLine ON dbo.QuarantineCase (ReturnReceiptLineId) WHERE ReturnReceiptLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_QuarantineCase_Item ON dbo.QuarantineCase (ItemId);
CREATE NONCLUSTERED INDEX IX_QuarantineCase_StockBatch ON dbo.QuarantineCase (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_QuarantineCase_Unit ON dbo.QuarantineCase (UnitId) WHERE UnitId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_QuarantineCase_Warehouse ON dbo.QuarantineCase (WarehouseId);
CREATE NONCLUSTERED INDEX IX_QuarantineCase_Factory ON dbo.QuarantineCase (FactoryId);
CREATE NONCLUSTERED INDEX IX_QuarantineCase_StatusDocumentTypeId_StatusId ON dbo.QuarantineCase (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_QuarantineCase_ExecutedDisposition ON dbo.QuarantineCase (ExecutedDispositionId) WHERE ExecutedDispositionId IS NOT NULL;
GO
