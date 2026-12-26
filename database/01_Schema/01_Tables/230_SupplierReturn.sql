SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_SupplierReturn_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Requested, GoodsReturned, ReplacementReceived, CreditNoteReceived, Closed, Cancelled
CREATE TABLE dbo.SupplierReturn (
    Id                     BIGINT       NOT NULL IDENTITY(1,1),
    ReturnNumber           NVARCHAR(30) NOT NULL,
    SupplierId             BIGINT       NOT NULL,
    PurchaseOrderId        BIGINT       NOT NULL,
    GoodsReceiptId         BIGINT       NULL,
    InspectionId           BIGINT       NULL,
    NonConformanceReportId BIGINT       NULL,
    FactoryId              BIGINT       NOT NULL,
    ReasonId               BIGINT       NOT NULL,
    RequestedOutcomeId     BIGINT       NOT NULL,  -- Replacement or CreditNote
    ReturnShipmentId       BIGINT       NULL,      -- Arranged by logistics
    ReplacementDueDate     DATE         NULL,
    StatusDocumentTypeId   BIGINT       NOT NULL,
    StatusId               BIGINT       NOT NULL,
    IsSimulated            BIT          NOT NULL CONSTRAINT DF_SupplierReturn_IsSimulated DEFAULT 0,
    IsDeleted              BIT          NOT NULL CONSTRAINT DF_SupplierReturn_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3) NOT NULL CONSTRAINT DF_SupplierReturn_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT       NOT NULL,
    UpdatedAt              DATETIME2(3) NULL,
    UpdatedById            BIGINT       NULL,
    RowVersion             ROWVERSION   NOT NULL,
    DeletedAt              DATETIME2(3) NULL,
    DeletedById            BIGINT       NULL,

    CONSTRAINT PK_SupplierReturn PRIMARY KEY (Id),
    CONSTRAINT FK_SupplierReturn_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_SupplierReturn_PurchaseOrderId FOREIGN KEY (PurchaseOrderId) REFERENCES dbo.PurchaseOrder(Id),
    CONSTRAINT FK_SupplierReturn_GoodsReceiptId FOREIGN KEY (GoodsReceiptId) REFERENCES dbo.GoodsReceipt(Id),
    CONSTRAINT FK_SupplierReturn_InspectionId FOREIGN KEY (InspectionId) REFERENCES dbo.Inspection(Id),
    CONSTRAINT FK_SupplierReturn_NonConformanceReportId FOREIGN KEY (NonConformanceReportId) REFERENCES dbo.NonConformanceReport(Id),
    CONSTRAINT FK_SupplierReturn_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_SupplierReturn_ReasonId FOREIGN KEY (ReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_SupplierReturn_RequestedOutcomeId FOREIGN KEY (RequestedOutcomeId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_SupplierReturn_ReturnShipmentId FOREIGN KEY (ReturnShipmentId) REFERENCES dbo.ReturnShipment(Id),
    CONSTRAINT FK_SupplierReturn_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_SupplierReturn_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_SupplierReturn_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierReturn_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierReturn_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SupplierReturn_Number
    ON dbo.SupplierReturn (ReturnNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierReturn_Supplier ON dbo.SupplierReturn (SupplierId);
CREATE NONCLUSTERED INDEX IX_SupplierReturn_PurchaseOrder ON dbo.SupplierReturn (PurchaseOrderId);
CREATE NONCLUSTERED INDEX IX_SupplierReturn_GoodsReceipt ON dbo.SupplierReturn (GoodsReceiptId) WHERE GoodsReceiptId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierReturn_Inspection ON dbo.SupplierReturn (InspectionId) WHERE InspectionId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierReturn_NonConformanceReport ON dbo.SupplierReturn (NonConformanceReportId) WHERE NonConformanceReportId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierReturn_Factory ON dbo.SupplierReturn (FactoryId);
CREATE NONCLUSTERED INDEX IX_SupplierReturn_ReturnShipment ON dbo.SupplierReturn (ReturnShipmentId) WHERE ReturnShipmentId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierReturn_StatusDocumentTypeId_StatusId ON dbo.SupplierReturn (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_SupplierReturn_Reason ON dbo.SupplierReturn (ReasonId);
CREATE NONCLUSTERED INDEX IX_SupplierReturn_RequestedOutcome ON dbo.SupplierReturn (RequestedOutcomeId);
GO
