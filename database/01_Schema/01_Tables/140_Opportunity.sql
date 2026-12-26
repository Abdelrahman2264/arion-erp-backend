SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Opportunity_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, Won, Lost
-- TRIGGER: LostReasonId is required when the status is Lost
CREATE TABLE dbo.Opportunity (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    OpportunityNumber    NVARCHAR(30)  NOT NULL,
    LeadId               BIGINT        NULL,
    CustomerCompanyId    BIGINT        NOT NULL,  -- Created as prospect at conversion
    OwnerId              BIGINT        NOT NULL,
    OwningFactoryId      BIGINT        NOT NULL,
    PipelineStageId      BIGINT        NOT NULL,
    ExpectedValue        DECIMAL(18,2) NULL,
    CurrencyId           BIGINT        NULL,
    ExpectedCloseDate    DATE          NULL,
    PaymentTermId        BIGINT        NULL,      -- Requested payment terms
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    LostReasonId         BIGINT        NULL,      -- Required when lost
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_Opportunity_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_Opportunity_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_Opportunity_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_Opportunity PRIMARY KEY (Id),
    CONSTRAINT FK_Opportunity_LeadId FOREIGN KEY (LeadId) REFERENCES dbo.Lead(Id),
    CONSTRAINT FK_Opportunity_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_Opportunity_OwnerId FOREIGN KEY (OwnerId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Opportunity_OwningFactoryId FOREIGN KEY (OwningFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Opportunity_PipelineStageId FOREIGN KEY (PipelineStageId) REFERENCES dbo.PipelineStage(Id),
    CONSTRAINT FK_Opportunity_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_Opportunity_PaymentTermId FOREIGN KEY (PaymentTermId) REFERENCES dbo.PaymentTerm(Id),
    CONSTRAINT FK_Opportunity_LostReasonId FOREIGN KEY (LostReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_Opportunity_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Opportunity_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Opportunity_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Opportunity_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Opportunity_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Opportunity_Number
    ON dbo.Opportunity (OpportunityNumber);

CREATE UNIQUE INDEX UX_Opportunity_Lead
    ON dbo.Opportunity (LeadId)
    WHERE LeadId IS NOT NULL AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Opportunity_Lead ON dbo.Opportunity (LeadId) WHERE LeadId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Opportunity_CustomerCompany ON dbo.Opportunity (CustomerCompanyId);
CREATE NONCLUSTERED INDEX IX_Opportunity_Owner ON dbo.Opportunity (OwnerId);
CREATE NONCLUSTERED INDEX IX_Opportunity_OwningFactory ON dbo.Opportunity (OwningFactoryId);
CREATE NONCLUSTERED INDEX IX_Opportunity_PipelineStage ON dbo.Opportunity (PipelineStageId);
CREATE NONCLUSTERED INDEX IX_Opportunity_StatusDocumentTypeId_StatusId ON dbo.Opportunity (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_Opportunity_ExpectedCloseDate ON dbo.Opportunity (ExpectedCloseDate);
CREATE NONCLUSTERED INDEX IX_Opportunity_Currency ON dbo.Opportunity (CurrencyId) WHERE CurrencyId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Opportunity_PaymentTerm ON dbo.Opportunity (PaymentTermId) WHERE PaymentTermId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Opportunity_LostReason ON dbo.Opportunity (LostReasonId) WHERE LostReasonId IS NOT NULL;
GO
