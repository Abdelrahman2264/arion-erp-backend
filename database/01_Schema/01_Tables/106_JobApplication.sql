SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_JobApplication_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Applied, Interview, Offer, Hired, Rejected
-- TRIGGER: RejectionReasonId is required when the status is Rejected
CREATE TABLE dbo.JobApplication (
    Id                   BIGINT         NOT NULL IDENTITY(1,1),
    VacancyId            BIGINT         NOT NULL,
    CandidateId          BIGINT         NOT NULL,
    ApplicationDate      DATE           NOT NULL,
    StatusDocumentTypeId BIGINT         NOT NULL,
    StatusId             BIGINT         NOT NULL,
    StageNotes           NVARCHAR(2000) NULL,
    RejectionReasonId    BIGINT         NULL,  -- Required when rejected
    IsSimulated          BIT            NOT NULL CONSTRAINT DF_JobApplication_IsSimulated DEFAULT 0,
    IsDeleted            BIT            NOT NULL CONSTRAINT DF_JobApplication_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)   NOT NULL CONSTRAINT DF_JobApplication_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT         NOT NULL,
    UpdatedAt            DATETIME2(3)   NULL,
    UpdatedById          BIGINT         NULL,
    RowVersion           ROWVERSION     NOT NULL,
    DeletedAt            DATETIME2(3)   NULL,
    DeletedById          BIGINT         NULL,

    CONSTRAINT PK_JobApplication PRIMARY KEY (Id),
    CONSTRAINT FK_JobApplication_VacancyId FOREIGN KEY (VacancyId) REFERENCES dbo.Vacancy(Id),
    CONSTRAINT FK_JobApplication_CandidateId FOREIGN KEY (CandidateId) REFERENCES dbo.Candidate(Id),
    CONSTRAINT FK_JobApplication_RejectionReasonId FOREIGN KEY (RejectionReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_JobApplication_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_JobApplication_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_JobApplication_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_JobApplication_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_JobApplication_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_JobApplication
    ON dbo.JobApplication (VacancyId, CandidateId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_JobApplication_Candidate ON dbo.JobApplication (CandidateId);
CREATE NONCLUSTERED INDEX IX_JobApplication_StatusDocumentTypeId_StatusId ON dbo.JobApplication (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_JobApplication_RejectionReason ON dbo.JobApplication (RejectionReasonId) WHERE RejectionReasonId IS NOT NULL;
GO
