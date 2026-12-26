SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: a requirement may appear in only one requisition line that is not in a Rejected or Cancelled requisition
CREATE TABLE dbo.PurchaseRequisitionLine (
    Id                      BIGINT        NOT NULL IDENTITY(1,1),
    PurchaseRequisitionId   BIGINT        NOT NULL,
    [LineNo]                INT           NOT NULL,  -- LineNo is a reserved word
    PurchaseRequirementId   BIGINT        NOT NULL,
    ItemId                  BIGINT        NOT NULL,
    Quantity                DECIMAL(18,3) NOT NULL,
    UnitOfMeasureId         BIGINT        NOT NULL,
    SuggestedSupplierId     BIGINT        NULL,      -- Officer's proposal
    EstimatedUnitPrice      DECIMAL(18,4) NULL,
    EstimatedCurrencyId     BIGINT        NULL,
    EstimatedLineAmountBase DECIMAL(18,2) NOT NULL,
    IsDeleted               BIT           NOT NULL CONSTRAINT DF_PurchaseRequisitionLine_IsDeleted DEFAULT 0,
    CreatedAt               DATETIME2(3)  NOT NULL CONSTRAINT DF_PurchaseRequisitionLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById             BIGINT        NOT NULL,
    UpdatedAt               DATETIME2(3)  NULL,
    UpdatedById             BIGINT        NULL,
    RowVersion              ROWVERSION    NOT NULL,
    DeletedAt               DATETIME2(3)  NULL,
    DeletedById             BIGINT        NULL,

    CONSTRAINT PK_PurchaseRequisitionLine PRIMARY KEY (Id),
    CONSTRAINT FK_PurchaseRequisitionLine_PurchaseRequisitionId FOREIGN KEY (PurchaseRequisitionId) REFERENCES dbo.PurchaseRequisition(Id),
    CONSTRAINT FK_PurchaseRequisitionLine_PurchaseRequirementId FOREIGN KEY (PurchaseRequirementId) REFERENCES dbo.PurchaseRequirement(Id),
    CONSTRAINT FK_PurchaseRequisitionLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_PurchaseRequisitionLine_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_PurchaseRequisitionLine_SuggestedSupplierId FOREIGN KEY (SuggestedSupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_PurchaseRequisitionLine_EstimatedCurrencyId FOREIGN KEY (EstimatedCurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_PurchaseRequisitionLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseRequisitionLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PurchaseRequisitionLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_RequisitionLine
    ON dbo.PurchaseRequisitionLine (PurchaseRequisitionId, [LineNo])
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PurchaseRequisitionLine_PurchaseRequirement ON dbo.PurchaseRequisitionLine (PurchaseRequirementId);
CREATE NONCLUSTERED INDEX IX_PurchaseRequisitionLine_Item ON dbo.PurchaseRequisitionLine (ItemId);
CREATE NONCLUSTERED INDEX IX_PurchaseRequisitionLine_SuggestedSupplier ON dbo.PurchaseRequisitionLine (SuggestedSupplierId) WHERE SuggestedSupplierId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PurchaseRequisitionLine_UnitOfMeasure ON dbo.PurchaseRequisitionLine (UnitOfMeasureId);
CREATE NONCLUSTERED INDEX IX_PurchaseRequisitionLine_EstimatedCurrency ON dbo.PurchaseRequisitionLine (EstimatedCurrencyId) WHERE EstimatedCurrencyId IS NOT NULL;
GO
