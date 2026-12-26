SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_SalaryStructure_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, PendingApproval, Approved, Rejected, Superseded
-- TRIGGER: periods of the same EmployeeId must not overlap; the requester and approver cannot be the user linked to EmployeeId
-- Salary data is visible only to the payroll officer and HR manager
CREATE TABLE dbo.SalaryStructure (
    Id                        BIGINT        NOT NULL IDENTITY(1,1),
    EmployeeId                BIGINT        NOT NULL,
    EffectiveFrom             DATE          NOT NULL,
    EffectiveTo               DATE          NULL,
    BasicSalary               DECIMAL(18,2) NOT NULL,  -- Base currency
    ChangeReason              NVARCHAR(300) NOT NULL,
    PreviousSalaryStructureId BIGINT        NULL,
    StatusDocumentTypeId      BIGINT        NOT NULL,
    StatusId                  BIGINT        NOT NULL,
    ApprovedAt                DATETIME2(3)  NULL,
    IsSimulated               BIT           NOT NULL CONSTRAINT DF_SalaryStructure_IsSimulated DEFAULT 0,
    IsDeleted                 BIT           NOT NULL CONSTRAINT DF_SalaryStructure_IsDeleted DEFAULT 0,
    CreatedAt                 DATETIME2(3)  NOT NULL CONSTRAINT DF_SalaryStructure_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById               BIGINT        NOT NULL,
    UpdatedAt                 DATETIME2(3)  NULL,
    UpdatedById               BIGINT        NULL,
    RowVersion                ROWVERSION    NOT NULL,
    DeletedAt                 DATETIME2(3)  NULL,
    DeletedById               BIGINT        NULL,

    CONSTRAINT PK_SalaryStructure PRIMARY KEY (Id),
    CONSTRAINT CK_SalaryStructure_EffectiveTo CHECK (EffectiveTo IS NULL OR EffectiveTo >= EffectiveFrom),
    CONSTRAINT CK_SalaryStructure_BasicSalary CHECK (BasicSalary >= 0),
    CONSTRAINT FK_SalaryStructure_EmployeeId FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(Id),
    CONSTRAINT FK_SalaryStructure_PreviousSalaryStructureId FOREIGN KEY (PreviousSalaryStructureId) REFERENCES dbo.SalaryStructure(Id),
    CONSTRAINT FK_SalaryStructure_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_SalaryStructure_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_SalaryStructure_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalaryStructure_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalaryStructure_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SalaryStructure
    ON dbo.SalaryStructure (EmployeeId, EffectiveFrom)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SalaryStructure_PreviousSalaryStructure ON dbo.SalaryStructure (PreviousSalaryStructureId) WHERE PreviousSalaryStructureId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SalaryStructure_StatusDocumentTypeId_StatusId ON dbo.SalaryStructure (StatusDocumentTypeId, StatusId);
GO
