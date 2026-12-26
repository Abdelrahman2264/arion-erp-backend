SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SalesSettlement (
    Id                       BIGINT        NOT NULL IDENTITY(1,1),
    SalesInvoiceId           BIGINT        NOT NULL,  -- Target invoice
    PaymentId                BIGINT        NULL,      -- Source when a payment
    CreditNoteId             BIGINT        NULL,      -- Source when a credit note
    AllocationDate           DATE          NOT NULL,
    AllocatedAmount          DECIMAL(18,2) NOT NULL,  -- Invoice currency
    AllocatedAmountBase      DECIMAL(18,2) NOT NULL,
    RealisedFxDifferenceBase DECIMAL(18,2) NOT NULL,
    IsDeleted                BIT           NOT NULL CONSTRAINT DF_SalesSettlement_IsDeleted DEFAULT 0,
    CreatedAt                DATETIME2(3)  NOT NULL CONSTRAINT DF_SalesSettlement_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById              BIGINT        NOT NULL,
    UpdatedAt                DATETIME2(3)  NULL,
    UpdatedById              BIGINT        NULL,
    RowVersion               ROWVERSION    NOT NULL,
    DeletedAt                DATETIME2(3)  NULL,
    DeletedById              BIGINT        NULL,

    CONSTRAINT PK_SalesSettlement PRIMARY KEY (Id),
    CONSTRAINT CK_SalesSettlement CHECK (
        ((PaymentId IS NOT NULL AND CreditNoteId IS NULL) OR (PaymentId IS NULL AND CreditNoteId IS NOT NULL))
        AND AllocatedAmount > 0),
    CONSTRAINT FK_SalesSettlement_SalesInvoiceId FOREIGN KEY (SalesInvoiceId) REFERENCES dbo.SalesInvoice(Id),
    CONSTRAINT FK_SalesSettlement_PaymentId FOREIGN KEY (PaymentId) REFERENCES dbo.Payment(Id),
    CONSTRAINT FK_SalesSettlement_CreditNoteId FOREIGN KEY (CreditNoteId) REFERENCES dbo.SalesInvoice(Id),
    CONSTRAINT FK_SalesSettlement_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesSettlement_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalesSettlement_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_SalesSettlement
    ON dbo.SalesSettlement (SalesInvoiceId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SalesSettlement_Payment ON dbo.SalesSettlement (PaymentId) WHERE PaymentId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalesSettlement_CreditNote ON dbo.SalesSettlement (CreditNoteId) WHERE CreditNoteId IS NOT NULL;
GO
