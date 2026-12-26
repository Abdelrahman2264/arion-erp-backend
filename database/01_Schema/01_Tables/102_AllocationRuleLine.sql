SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: the shares of one AllocationRuleId must sum to 100
CREATE TABLE dbo.AllocationRuleLine (
    Id               BIGINT       NOT NULL IDENTITY(1,1),
    AllocationRuleId BIGINT       NOT NULL,
    CostCenterId     BIGINT       NOT NULL,
    PercentShare     DECIMAL(9,4) NOT NULL,
    IsDeleted        BIT          NOT NULL CONSTRAINT DF_AllocationRuleLine_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3) NOT NULL CONSTRAINT DF_AllocationRuleLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT       NOT NULL,
    UpdatedAt        DATETIME2(3) NULL,
    UpdatedById      BIGINT       NULL,
    RowVersion       ROWVERSION   NOT NULL,
    DeletedAt        DATETIME2(3) NULL,
    DeletedById      BIGINT       NULL,

    CONSTRAINT PK_AllocationRuleLine PRIMARY KEY (Id),
    CONSTRAINT CK_AllocationRuleLine_PercentShare CHECK (PercentShare BETWEEN 0 AND 100),
    CONSTRAINT FK_AllocationRuleLine_AllocationRuleId FOREIGN KEY (AllocationRuleId) REFERENCES dbo.AllocationRule(Id),
    CONSTRAINT FK_AllocationRuleLine_CostCenterId FOREIGN KEY (CostCenterId) REFERENCES dbo.CostCenter(Id),
    CONSTRAINT FK_AllocationRuleLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AllocationRuleLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AllocationRuleLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AllocationRuleLine
    ON dbo.AllocationRuleLine (AllocationRuleId, CostCenterId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_AllocationRuleLine_CostCenter ON dbo.AllocationRuleLine (CostCenterId);
GO
