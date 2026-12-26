SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Quotation_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Sent, Accepted, Rejected, Expired
-- Deferred: FK_Quotation_Accepted (AcceptedVersionId, Id) -> QuotationVersion (Id, QuotationId) needs UX_QuotationVersion_FkTarget first
CREATE TABLE dbo.Quotation (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    QuotationNumber      NVARCHAR(30) NOT NULL,
    OpportunityId        BIGINT       NOT NULL,
    CustomerCompanyId    BIGINT       NOT NULL,
    OwningFactoryId      BIGINT       NOT NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    CurrentVersionNo     INT          NOT NULL,
    AcceptedVersionId    BIGINT       NULL,  -- Composite FK (AcceptedVersionId, Id) to QuotationVersion (Id, QuotationId) added later
    RejectionReasonId    BIGINT       NULL,
    SentAt               DATETIME2(3) NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_Quotation_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_Quotation_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_Quotation_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_Quotation PRIMARY KEY (Id),
    CONSTRAINT FK_Quotation_OpportunityId FOREIGN KEY (OpportunityId) REFERENCES dbo.Opportunity(Id),
    CONSTRAINT FK_Quotation_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_Quotation_OwningFactoryId FOREIGN KEY (OwningFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Quotation_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Quotation_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Quotation_RejectionReasonId FOREIGN KEY (RejectionReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_Quotation_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Quotation_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Quotation_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Quotation_Number
    ON dbo.Quotation (QuotationNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Quotation_Opportunity ON dbo.Quotation (OpportunityId);
CREATE NONCLUSTERED INDEX IX_Quotation_CustomerCompany ON dbo.Quotation (CustomerCompanyId);
CREATE NONCLUSTERED INDEX IX_Quotation_OwningFactory ON dbo.Quotation (OwningFactoryId);
CREATE NONCLUSTERED INDEX IX_Quotation_StatusDocumentTypeId_StatusId ON dbo.Quotation (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_Quotation_AcceptedVersionId_Id ON dbo.Quotation (AcceptedVersionId, Id);
CREATE NONCLUSTERED INDEX IX_Quotation_RejectionReason ON dbo.Quotation (RejectionReasonId) WHERE RejectionReasonId IS NOT NULL;
GO
