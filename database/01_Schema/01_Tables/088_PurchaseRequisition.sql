SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PurchaseRequisition_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Submitted, Approved, Rejected, PartiallyOrdered, Ordered, Cancelled
-- TRIGGER: RejectionReasonId is required when the status is Rejected
CREATE TABLE dbo.PurchaseRequisition (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    RequisitionNumber    NVARCHAR(30)  NOT NULL,
    FactoryId            BIGINT        NOT NULL,
    RequiredByDate       DATE          NULL,
    TotalAmountBase      DECIMAL(18,2) NOT NULL,  -- Estimated base-currency value; compared to approval tiers
    RejectionReasonId    BIGINT        NULL,      -- Required when rejected
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    Notes                NVARCHAR(500) NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_PurchaseRequisition_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_PurchaseRequisition_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_PurchaseRequisition_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_PurchaseRequisition PRIMARY KEY (Id),
    CONSTRAINT FK_PurchaseRequisition_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_PurchaseRequisition_RejectionReasonId FOREIGN KEY (RejectionReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_PurchaseRequisition_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PurchaseRequisition_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PurchaseRequisition_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseRequisition_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseRequisition_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Requisition_Number
    ON dbo.PurchaseRequisition (RequisitionNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PurchaseRequisition_Factory ON dbo.PurchaseRequisition (FactoryId);
CREATE NONCLUSTERED INDEX IX_PurchaseRequisition_StatusDocumentTypeId_StatusId ON dbo.PurchaseRequisition (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_PurchaseRequisition_RequiredByDate ON dbo.PurchaseRequisition (RequiredByDate);
CREATE NONCLUSTERED INDEX IX_PurchaseRequisition_RejectionReason ON dbo.PurchaseRequisition (RejectionReasonId) WHERE RejectionReasonId IS NOT NULL;
GO
