SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ADD LATER: FK_AssemblyIssue_NonConformanceReportId (NonConformanceReport does not exist yet)
-- CK_AssemblyIssue_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Reported, Decided, Resolved
CREATE TABLE dbo.AssemblyIssue (
    Id                     BIGINT         NOT NULL IDENTITY(1,1),
    IssueNumber            NVARCHAR(30)   NOT NULL,
    UnitId                 BIGINT         NOT NULL,
    ProductionBatchId      BIGINT         NOT NULL,
    CategoryId             BIGINT         NOT NULL,  -- DefectiveComponent, DamagedUnit, ProcessError
    ComponentItemId        BIGINT         NULL,
    Description            NVARCHAR(1000) NULL,
    ReportedAt             DATETIME2(3)   NOT NULL,
    DecisionId             BIGINT         NULL,      -- Rework, ReplaceComponent, Scrap
    DecidedAt              DATETIME2(3)   NULL,
    DecidedById            BIGINT         NULL,      -- Supervisor, or production manager above the limits
    NonConformanceReportId BIGINT         NULL,      -- FK to NonConformanceReport added later
    StatusDocumentTypeId   BIGINT         NOT NULL,
    StatusId               BIGINT         NOT NULL,
    IsSimulated            BIT            NOT NULL CONSTRAINT DF_AssemblyIssue_IsSimulated DEFAULT 0,
    IsDeleted              BIT            NOT NULL CONSTRAINT DF_AssemblyIssue_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3)   NOT NULL CONSTRAINT DF_AssemblyIssue_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT         NOT NULL,
    UpdatedAt              DATETIME2(3)   NULL,
    UpdatedById            BIGINT         NULL,
    RowVersion             ROWVERSION     NOT NULL,
    DeletedAt              DATETIME2(3)   NULL,
    DeletedById            BIGINT         NULL,

    CONSTRAINT PK_AssemblyIssue PRIMARY KEY (Id),
    CONSTRAINT FK_AssemblyIssue_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_AssemblyIssue_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_AssemblyIssue_CategoryId FOREIGN KEY (CategoryId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_AssemblyIssue_ComponentItemId FOREIGN KEY (ComponentItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_AssemblyIssue_DecisionId FOREIGN KEY (DecisionId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_AssemblyIssue_DecidedById FOREIGN KEY (DecidedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AssemblyIssue_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_AssemblyIssue_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_AssemblyIssue_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AssemblyIssue_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AssemblyIssue_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AssemblyIssue_Number
    ON dbo.AssemblyIssue (IssueNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_AssemblyIssue_Unit ON dbo.AssemblyIssue (UnitId);
CREATE NONCLUSTERED INDEX IX_AssemblyIssue_ProductionBatch ON dbo.AssemblyIssue (ProductionBatchId);
CREATE NONCLUSTERED INDEX IX_AssemblyIssue_ComponentItem ON dbo.AssemblyIssue (ComponentItemId) WHERE ComponentItemId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AssemblyIssue_DecidedBy ON dbo.AssemblyIssue (DecidedById) WHERE DecidedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AssemblyIssue_StatusDocumentTypeId_StatusId ON dbo.AssemblyIssue (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_AssemblyIssue_NonConformanceReport ON dbo.AssemblyIssue (NonConformanceReportId) WHERE NonConformanceReportId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AssemblyIssue_Category ON dbo.AssemblyIssue (CategoryId);
CREATE NONCLUSTERED INDEX IX_AssemblyIssue_Decision ON dbo.AssemblyIssue (DecisionId) WHERE DecisionId IS NOT NULL;
GO
