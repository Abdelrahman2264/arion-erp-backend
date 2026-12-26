SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_ApprovalRequest_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Pending, Approved, Rejected, Cancelled
CREATE TABLE dbo.ApprovalRequest (
    Id                   BIGINT         NOT NULL IDENTITY(1,1),
    RequestNumber        NVARCHAR(30)   NOT NULL,
    ApprovalTypeId       BIGINT         NOT NULL,
    DocumentTypeId       BIGINT         NOT NULL,
    SubjectRecordId      BIGINT         NOT NULL,  -- Polymorphic: no FK
    RequesterId          BIGINT         NOT NULL,  -- Cannot approve their own request
    FactoryId            BIGINT         NULL,      -- Scope filtering
    Amount               DECIMAL(18,2)  NULL,      -- Document currency
    CurrencyId           BIGINT         NULL,
    AmountBase           DECIMAL(18,2)  NULL,      -- Base currency; compared to tier limits
    Reason               NVARCHAR(1000) NULL,
    StatusDocumentTypeId BIGINT         NOT NULL,
    StatusId             BIGINT         NOT NULL,
    CurrentStepNo        INT            NOT NULL,
    RequestedAt          DATETIME2(3)   NOT NULL,
    DecidedAt            DATETIME2(3)   NULL,
    IsSimulated          BIT            NOT NULL CONSTRAINT DF_ApprovalRequest_IsSimulated DEFAULT 0,
    IsDeleted            BIT            NOT NULL CONSTRAINT DF_ApprovalRequest_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)   NOT NULL CONSTRAINT DF_ApprovalRequest_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT         NOT NULL,
    UpdatedAt            DATETIME2(3)   NULL,
    UpdatedById          BIGINT         NULL,
    RowVersion           ROWVERSION     NOT NULL,
    DeletedAt            DATETIME2(3)   NULL,
    DeletedById          BIGINT         NULL,

    CONSTRAINT PK_ApprovalRequest PRIMARY KEY (Id),
    CONSTRAINT FK_ApprovalRequest_ApprovalTypeId FOREIGN KEY (ApprovalTypeId) REFERENCES dbo.ApprovalType(Id),
    CONSTRAINT FK_ApprovalRequest_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ApprovalRequest_RequesterId FOREIGN KEY (RequesterId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalRequest_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_ApprovalRequest_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_ApprovalRequest_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ApprovalRequest_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_ApprovalRequest_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalRequest_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalRequest_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ApprovalRequest_Number
    ON dbo.ApprovalRequest (RequestNumber);

CREATE INDEX IX_ApprovalRequest_Subject
    ON dbo.ApprovalRequest (DocumentTypeId, SubjectRecordId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ApprovalRequest_ApprovalType ON dbo.ApprovalRequest (ApprovalTypeId);
CREATE NONCLUSTERED INDEX IX_ApprovalRequest_Requester ON dbo.ApprovalRequest (RequesterId);
CREATE NONCLUSTERED INDEX IX_ApprovalRequest_Factory ON dbo.ApprovalRequest (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ApprovalRequest_StatusDocumentTypeId_StatusId ON dbo.ApprovalRequest (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_ApprovalRequest_Currency ON dbo.ApprovalRequest (CurrencyId) WHERE CurrencyId IS NOT NULL;
GO
