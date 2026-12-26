SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_JobOffer_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, PendingApproval, Approved, Rejected, Accepted, Declined, Withdrawn
CREATE TABLE dbo.JobOffer (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    OfferNumber          NVARCHAR(30)  NOT NULL,
    JobApplicationId     BIGINT        NOT NULL,
    ProposedSalary       DECIMAL(18,2) NOT NULL,  -- Base currency
    ProposedStartDate    DATE          NOT NULL,
    ExpiresOn            DATE          NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    EmployeeId           BIGINT        NULL,      -- Set when the candidate is hired
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_JobOffer_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_JobOffer_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_JobOffer_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_JobOffer PRIMARY KEY (Id),
    CONSTRAINT CK_JobOffer_ProposedSalary CHECK (ProposedSalary > 0),
    CONSTRAINT FK_JobOffer_JobApplicationId FOREIGN KEY (JobApplicationId) REFERENCES dbo.JobApplication(Id),
    CONSTRAINT FK_JobOffer_EmployeeId FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(Id),
    CONSTRAINT FK_JobOffer_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_JobOffer_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_JobOffer_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_JobOffer_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_JobOffer_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_JobOffer_Number
    ON dbo.JobOffer (OfferNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_JobOffer_JobApplication ON dbo.JobOffer (JobApplicationId);
CREATE NONCLUSTERED INDEX IX_JobOffer_Employee ON dbo.JobOffer (EmployeeId) WHERE EmployeeId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_JobOffer_StatusDocumentTypeId_StatusId ON dbo.JobOffer (StatusDocumentTypeId, StatusId);
GO
