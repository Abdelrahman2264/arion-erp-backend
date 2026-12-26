SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Cycles above the limit in BusinessLimit need approval
CREATE TABLE dbo.ReworkCycle (
    Id                     BIGINT       NOT NULL IDENTITY(1,1),
    UnitId                 BIGINT       NOT NULL,
    CycleNo                INT          NOT NULL,
    AssemblyIssueId        BIGINT       NULL,
    NonConformanceReportId BIGINT       NULL,
    StartedAt              DATETIME2(3) NOT NULL,
    FinishedAt             DATETIME2(3) NULL,
    Result                 NVARCHAR(10) NOT NULL,
    ReinspectionId         BIGINT       NULL,
    IsDeleted              BIT          NOT NULL CONSTRAINT DF_ReworkCycle_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3) NOT NULL CONSTRAINT DF_ReworkCycle_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT       NOT NULL,
    UpdatedAt              DATETIME2(3) NULL,
    UpdatedById            BIGINT       NULL,
    RowVersion             ROWVERSION   NOT NULL,
    DeletedAt              DATETIME2(3) NULL,
    DeletedById            BIGINT       NULL,

    CONSTRAINT PK_ReworkCycle PRIMARY KEY (Id),
    CONSTRAINT CK_ReworkCycle_Result CHECK (Result IN ('InProgress','Passed','Failed')),
    CONSTRAINT FK_ReworkCycle_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_ReworkCycle_AssemblyIssueId FOREIGN KEY (AssemblyIssueId) REFERENCES dbo.AssemblyIssue(Id),
    CONSTRAINT FK_ReworkCycle_NonConformanceReportId FOREIGN KEY (NonConformanceReportId) REFERENCES dbo.NonConformanceReport(Id),
    CONSTRAINT FK_ReworkCycle_ReinspectionId FOREIGN KEY (ReinspectionId) REFERENCES dbo.Inspection(Id),
    CONSTRAINT FK_ReworkCycle_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReworkCycle_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReworkCycle_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ReworkCycle
    ON dbo.ReworkCycle (UnitId, CycleNo)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ReworkCycle_AssemblyIssue ON dbo.ReworkCycle (AssemblyIssueId) WHERE AssemblyIssueId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ReworkCycle_NonConformanceReport ON dbo.ReworkCycle (NonConformanceReportId) WHERE NonConformanceReportId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ReworkCycle_Reinspection ON dbo.ReworkCycle (ReinspectionId) WHERE ReinspectionId IS NOT NULL;
GO
