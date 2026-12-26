SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.BatchCost (
    Id                  BIGINT        NOT NULL IDENTITY(1,1),
    ProductionBatchId   BIGINT        NOT NULL,
    MaterialCostBase    DECIMAL(18,2) NOT NULL,
    LabourCostBase      DECIMAL(18,2) NOT NULL,
    OverheadCostBase    DECIMAL(18,2) NOT NULL,
    TotalCostBase       DECIMAL(18,2) NOT NULL,
    LabourRateApplied   DECIMAL(18,4) NOT NULL,  -- Rate snapshot from BusinessLimit
    OverheadRateApplied DECIMAL(18,4) NOT NULL,
    CalculatedAt        DATETIME2(3)  NOT NULL,
    JournalEntryId      BIGINT        NULL,
    IsDeleted           BIT           NOT NULL CONSTRAINT DF_BatchCost_IsDeleted DEFAULT 0,
    CreatedAt           DATETIME2(3)  NOT NULL CONSTRAINT DF_BatchCost_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById         BIGINT        NOT NULL,
    UpdatedAt           DATETIME2(3)  NULL,
    UpdatedById         BIGINT        NULL,
    RowVersion          ROWVERSION    NOT NULL,
    DeletedAt           DATETIME2(3)  NULL,
    DeletedById         BIGINT        NULL,

    CONSTRAINT PK_BatchCost PRIMARY KEY (Id),
    CONSTRAINT CK_BatchCost_Total CHECK (TotalCostBase = MaterialCostBase + LabourCostBase + OverheadCostBase),
    CONSTRAINT FK_BatchCost_ProductionBatchId FOREIGN KEY (ProductionBatchId) REFERENCES dbo.ProductionBatch(Id),
    CONSTRAINT FK_BatchCost_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_BatchCost_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BatchCost_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BatchCost_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- One per batch
CREATE UNIQUE INDEX UX_BatchCost
    ON dbo.BatchCost (ProductionBatchId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_BatchCost_JournalEntry ON dbo.BatchCost (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
GO
