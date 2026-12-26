SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PayrollAdjustment (
    Id                  BIGINT        NOT NULL IDENTITY(1,1),
    EmployeeId          BIGINT        NOT NULL,
    PayrollMonth        DATE          NOT NULL,  -- First day of the month
    AdjustmentType      NVARCHAR(17)  NOT NULL,
    Amount              DECIMAL(18,2) NOT NULL,
    Notes               NVARCHAR(300) NULL,
    AppliedPayrollRunId BIGINT        NULL,      -- Set when a run consumes it
    IsDeleted           BIT           NOT NULL CONSTRAINT DF_PayrollAdjustment_IsDeleted DEFAULT 0,
    CreatedAt           DATETIME2(3)  NOT NULL CONSTRAINT DF_PayrollAdjustment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById         BIGINT        NOT NULL,
    UpdatedAt           DATETIME2(3)  NULL,
    UpdatedById         BIGINT        NULL,
    RowVersion          ROWVERSION    NOT NULL,
    DeletedAt           DATETIME2(3)  NULL,
    DeletedById         BIGINT        NULL,

    CONSTRAINT PK_PayrollAdjustment PRIMARY KEY (Id),
    CONSTRAINT CK_PayrollAdjustment_AdjustmentType CHECK (AdjustmentType IN ('Bonus','AdvanceDeduction','LoanDeduction')),
    CONSTRAINT CK_PayrollAdjustment_Amount CHECK (Amount > 0),
    CONSTRAINT FK_PayrollAdjustment_EmployeeId FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(Id),
    CONSTRAINT FK_PayrollAdjustment_AppliedPayrollRunId FOREIGN KEY (AppliedPayrollRunId) REFERENCES dbo.PayrollRun(Id),
    CONSTRAINT FK_PayrollAdjustment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollAdjustment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollAdjustment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PayrollAdjustment_Employee ON dbo.PayrollAdjustment (EmployeeId);
CREATE NONCLUSTERED INDEX IX_PayrollAdjustment_AppliedPayrollRun ON dbo.PayrollAdjustment (AppliedPayrollRunId) WHERE AppliedPayrollRunId IS NOT NULL;
GO
