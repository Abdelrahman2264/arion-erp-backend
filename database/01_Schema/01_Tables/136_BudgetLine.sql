SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.BudgetLine (
    Id               BIGINT        NOT NULL IDENTITY(1,1),
    BudgetId         BIGINT        NOT NULL,
    FiscalPeriodId   BIGINT        NOT NULL,
    CostCenterId     BIGINT        NOT NULL,
    BudgetAmountBase DECIMAL(18,2) NOT NULL,
    IsDeleted        BIT           NOT NULL CONSTRAINT DF_BudgetLine_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_BudgetLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT        NOT NULL,
    UpdatedAt        DATETIME2(3)  NULL,
    UpdatedById      BIGINT        NULL,
    RowVersion       ROWVERSION    NOT NULL,
    DeletedAt        DATETIME2(3)  NULL,
    DeletedById      BIGINT        NULL,

    CONSTRAINT PK_BudgetLine PRIMARY KEY (Id),
    CONSTRAINT CK_BudgetLine_BudgetAmountBase CHECK (BudgetAmountBase >= 0),
    CONSTRAINT FK_BudgetLine_BudgetId FOREIGN KEY (BudgetId) REFERENCES dbo.Budget(Id),
    CONSTRAINT FK_BudgetLine_FiscalPeriodId FOREIGN KEY (FiscalPeriodId) REFERENCES dbo.FiscalPeriod(Id),
    CONSTRAINT FK_BudgetLine_CostCenterId FOREIGN KEY (CostCenterId) REFERENCES dbo.CostCenter(Id),
    CONSTRAINT FK_BudgetLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BudgetLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BudgetLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_BudgetLine
    ON dbo.BudgetLine (BudgetId, FiscalPeriodId, CostCenterId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_BudgetLine_FiscalPeriod ON dbo.BudgetLine (FiscalPeriodId);
CREATE NONCLUSTERED INDEX IX_BudgetLine_CostCenter ON dbo.BudgetLine (CostCenterId);
GO
