SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ScrapRecord (
    Id                           BIGINT        NOT NULL IDENTITY(1,1),
    ScrapNumber                  NVARCHAR(30)  NOT NULL,
    UnitId                       BIGINT        NOT NULL,
    ProductionOrderId            BIGINT        NOT NULL,
    AssemblyIssueId              BIGINT        NULL,
    NonConformanceReportId       BIGINT        NULL,
    ScrapValueBase               DECIMAL(18,2) NOT NULL,
    ScrappedAt                   DATETIME2(3)  NOT NULL,
    ReplacementProductionOrderId BIGINT        NULL,
    StockMovementId              BIGINT        NULL,
    JournalEntryId               BIGINT        NULL,
    IsSimulated                  BIT           NOT NULL CONSTRAINT DF_ScrapRecord_IsSimulated DEFAULT 0,
    IsDeleted                    BIT           NOT NULL CONSTRAINT DF_ScrapRecord_IsDeleted DEFAULT 0,
    CreatedAt                    DATETIME2(3)  NOT NULL CONSTRAINT DF_ScrapRecord_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                  BIGINT        NOT NULL,
    UpdatedAt                    DATETIME2(3)  NULL,
    UpdatedById                  BIGINT        NULL,
    RowVersion                   ROWVERSION    NOT NULL,
    DeletedAt                    DATETIME2(3)  NULL,
    DeletedById                  BIGINT        NULL,

    CONSTRAINT PK_ScrapRecord PRIMARY KEY (Id),
    CONSTRAINT FK_ScrapRecord_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_ScrapRecord_ProductionOrderId FOREIGN KEY (ProductionOrderId) REFERENCES dbo.ProductionOrder(Id),
    CONSTRAINT FK_ScrapRecord_AssemblyIssueId FOREIGN KEY (AssemblyIssueId) REFERENCES dbo.AssemblyIssue(Id),
    CONSTRAINT FK_ScrapRecord_NonConformanceReportId FOREIGN KEY (NonConformanceReportId) REFERENCES dbo.NonConformanceReport(Id),
    CONSTRAINT FK_ScrapRecord_ReplacementProductionOrderId FOREIGN KEY (ReplacementProductionOrderId) REFERENCES dbo.ProductionOrder(Id),
    CONSTRAINT FK_ScrapRecord_StockMovementId FOREIGN KEY (StockMovementId) REFERENCES dbo.StockMovement(Id),
    CONSTRAINT FK_ScrapRecord_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_ScrapRecord_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ScrapRecord_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ScrapRecord_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ScrapRecord_Number
    ON dbo.ScrapRecord (ScrapNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ScrapRecord_Unit ON dbo.ScrapRecord (UnitId);
CREATE NONCLUSTERED INDEX IX_ScrapRecord_ProductionOrder ON dbo.ScrapRecord (ProductionOrderId);
CREATE NONCLUSTERED INDEX IX_ScrapRecord_AssemblyIssue ON dbo.ScrapRecord (AssemblyIssueId) WHERE AssemblyIssueId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ScrapRecord_NonConformanceReport ON dbo.ScrapRecord (NonConformanceReportId) WHERE NonConformanceReportId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ScrapRecord_ReplacementProductionOrder ON dbo.ScrapRecord (ReplacementProductionOrderId) WHERE ReplacementProductionOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ScrapRecord_StockMovement ON dbo.ScrapRecord (StockMovementId) WHERE StockMovementId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ScrapRecord_JournalEntry ON dbo.ScrapRecord (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
GO
