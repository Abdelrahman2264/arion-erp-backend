SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SupplierSettlement (
    Id                       BIGINT        NOT NULL IDENTITY(1,1),
    SupplierInvoiceId        BIGINT        NOT NULL,  -- Target invoice
    PaymentId                BIGINT        NULL,      -- Source when a payment
    CreditNoteId             BIGINT        NULL,      -- Source when a credit note
    AllocationDate           DATE          NOT NULL,
    AllocatedAmount          DECIMAL(18,2) NOT NULL,  -- Invoice currency
    AllocatedAmountBase      DECIMAL(18,2) NOT NULL,
    RealisedFxDifferenceBase DECIMAL(18,2) NOT NULL,
    IsDeleted                BIT           NOT NULL CONSTRAINT DF_SupplierSettlement_IsDeleted DEFAULT 0,
    CreatedAt                DATETIME2(3)  NOT NULL CONSTRAINT DF_SupplierSettlement_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById              BIGINT        NOT NULL,
    UpdatedAt                DATETIME2(3)  NULL,
    UpdatedById              BIGINT        NULL,
    RowVersion               ROWVERSION    NOT NULL,
    DeletedAt                DATETIME2(3)  NULL,
    DeletedById              BIGINT        NULL,

    CONSTRAINT PK_SupplierSettlement PRIMARY KEY (Id),
    CONSTRAINT CK_SupplierSettlement CHECK (
        ((PaymentId IS NOT NULL AND CreditNoteId IS NULL) OR (PaymentId IS NULL AND CreditNoteId IS NOT NULL))
        AND AllocatedAmount > 0),
    CONSTRAINT FK_SupplierSettlement_SupplierInvoiceId FOREIGN KEY (SupplierInvoiceId) REFERENCES dbo.SupplierInvoice(Id),
    CONSTRAINT FK_SupplierSettlement_PaymentId FOREIGN KEY (PaymentId) REFERENCES dbo.Payment(Id),
    CONSTRAINT FK_SupplierSettlement_CreditNoteId FOREIGN KEY (CreditNoteId) REFERENCES dbo.SupplierInvoice(Id),
    CONSTRAINT FK_SupplierSettlement_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierSettlement_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierSettlement_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_SupplierSettlement
    ON dbo.SupplierSettlement (SupplierInvoiceId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierSettlement_Payment ON dbo.SupplierSettlement (PaymentId) WHERE PaymentId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierSettlement_CreditNote ON dbo.SupplierSettlement (CreditNoteId) WHERE CreditNoteId IS NOT NULL;
GO
