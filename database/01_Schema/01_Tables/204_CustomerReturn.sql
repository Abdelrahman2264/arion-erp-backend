SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ADD LATER: FK_CustomerReturn_CreditNoteInvoiceId -> SalesInvoice(Id) (SalesInvoice does not exist yet)
-- CK_CustomerReturn_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Requested, Approved, Rejected, PickupScheduled, Received, Inspected, Resolved, Cancelled
-- The replacement order is found through SalesOrder.ReplacementForReturnId, so that link is stored only once
CREATE TABLE dbo.CustomerReturn (
    Id                   BIGINT         NOT NULL IDENTITY(1,1),
    ReturnNumber         NVARCHAR(30)   NOT NULL,
    SalesOrderId         BIGINT         NOT NULL,
    CustomerCompanyId    BIGINT         NOT NULL,
    TicketId             BIGINT         NULL,  -- Optional: not every return starts from a ticket
    RequestedVia         NVARCHAR(7)    NOT NULL,
    ReasonId             BIGINT         NOT NULL,
    RequestedOutcomeId   BIGINT         NULL,  -- CreditNote, Refund, Replacement, Repair
    ApprovedOutcomeId    BIGINT         NULL,
    AuthorizationNumber  NVARCHAR(30)   NULL,  -- Created when the sales manager approves
    AuthorizedAt         DATETIME2(3)   NULL,
    CreditNoteInvoiceId  BIGINT         NULL,  -- FK to SalesInvoice added later
    RefundPaymentId      BIGINT         NULL,
    StatusDocumentTypeId BIGINT         NOT NULL,
    StatusId             BIGINT         NOT NULL,
    Notes                NVARCHAR(1000) NULL,
    IsSimulated          BIT            NOT NULL CONSTRAINT DF_CustomerReturn_IsSimulated DEFAULT 0,
    IsDeleted            BIT            NOT NULL CONSTRAINT DF_CustomerReturn_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)   NOT NULL CONSTRAINT DF_CustomerReturn_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT         NOT NULL,
    UpdatedAt            DATETIME2(3)   NULL,
    UpdatedById          BIGINT         NULL,
    RowVersion           ROWVERSION     NOT NULL,
    DeletedAt            DATETIME2(3)   NULL,
    DeletedById          BIGINT         NULL,

    CONSTRAINT PK_CustomerReturn PRIMARY KEY (Id),
    CONSTRAINT CK_CustomerReturn_RequestedVia CHECK (RequestedVia IN ('Sales','Portal','Support')),
    CONSTRAINT FK_CustomerReturn_SalesOrderId FOREIGN KEY (SalesOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_CustomerReturn_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_CustomerReturn_TicketId FOREIGN KEY (TicketId) REFERENCES dbo.Ticket(Id),
    CONSTRAINT FK_CustomerReturn_ReasonId FOREIGN KEY (ReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_CustomerReturn_RequestedOutcomeId FOREIGN KEY (RequestedOutcomeId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_CustomerReturn_ApprovedOutcomeId FOREIGN KEY (ApprovedOutcomeId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_CustomerReturn_RefundPaymentId FOREIGN KEY (RefundPaymentId) REFERENCES dbo.Payment(Id),
    CONSTRAINT FK_CustomerReturn_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_CustomerReturn_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_CustomerReturn_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerReturn_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerReturn_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_CustomerReturn_Number
    ON dbo.CustomerReturn (ReturnNumber);

CREATE UNIQUE INDEX UX_CustomerReturn_Auth
    ON dbo.CustomerReturn (AuthorizationNumber)
    WHERE AuthorizationNumber IS NOT NULL;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_CustomerReturn_SalesOrder ON dbo.CustomerReturn (SalesOrderId);
CREATE NONCLUSTERED INDEX IX_CustomerReturn_CustomerCompany ON dbo.CustomerReturn (CustomerCompanyId);
CREATE NONCLUSTERED INDEX IX_CustomerReturn_Ticket ON dbo.CustomerReturn (TicketId) WHERE TicketId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_CustomerReturn_RefundPayment ON dbo.CustomerReturn (RefundPaymentId) WHERE RefundPaymentId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_CustomerReturn_StatusDocumentTypeId_StatusId ON dbo.CustomerReturn (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_CustomerReturn_CreditNoteInvoice ON dbo.CustomerReturn (CreditNoteInvoiceId) WHERE CreditNoteInvoiceId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_CustomerReturn_Reason ON dbo.CustomerReturn (ReasonId);
CREATE NONCLUSTERED INDEX IX_CustomerReturn_RequestedOutcome ON dbo.CustomerReturn (RequestedOutcomeId) WHERE RequestedOutcomeId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_CustomerReturn_ApprovedOutcome ON dbo.CustomerReturn (ApprovedOutcomeId) WHERE ApprovedOutcomeId IS NOT NULL;
GO
