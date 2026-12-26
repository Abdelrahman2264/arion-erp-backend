SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PayrollLine (
    Id                       BIGINT        NOT NULL IDENTITY(1,1),
    PayrollRunId             BIGINT        NOT NULL,
    EmployeeId               BIGINT        NOT NULL,
    CostCenterId             BIGINT        NOT NULL,
    WorkedDays               DECIMAL(5,2)  NOT NULL,
    BasicSalaryBase          DECIMAL(18,2) NOT NULL,
    AllowancesBase           DECIMAL(18,2) NOT NULL,
    BonusesBase              DECIMAL(18,2) NOT NULL,
    OvertimeMinutes          INT           NOT NULL,
    OvertimePayBase          DECIMAL(18,2) NOT NULL,
    UnpaidLeaveDays          DECIMAL(5,2)  NOT NULL,
    UnpaidLeaveDeductionBase DECIMAL(18,2) NOT NULL,
    AdvanceLoanDeductionBase DECIMAL(18,2) NOT NULL,
    GrossPayBase             DECIMAL(18,2) NOT NULL,
    IncomeTaxBase            DECIMAL(18,2) NOT NULL,
    EmployeeInsuranceBase    DECIMAL(18,2) NOT NULL,
    EmployerInsuranceBase    DECIMAL(18,2) NOT NULL,
    OtherDeductionsBase      DECIMAL(18,2) NOT NULL,
    TotalDeductionsBase      DECIMAL(18,2) NOT NULL,
    NetPayBase               DECIMAL(18,2) NOT NULL,
    IsDeleted                BIT           NOT NULL CONSTRAINT DF_PayrollLine_IsDeleted DEFAULT 0,
    CreatedAt                DATETIME2(3)  NOT NULL CONSTRAINT DF_PayrollLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById              BIGINT        NOT NULL,
    UpdatedAt                DATETIME2(3)  NULL,
    UpdatedById              BIGINT        NULL,
    RowVersion               ROWVERSION    NOT NULL,
    DeletedAt                DATETIME2(3)  NULL,
    DeletedById              BIGINT        NULL,

    CONSTRAINT PK_PayrollLine PRIMARY KEY (Id),
    CONSTRAINT CK_PayrollLine_NetPayBase CHECK (NetPayBase = GrossPayBase - TotalDeductionsBase),
    CONSTRAINT FK_PayrollLine_PayrollRunId FOREIGN KEY (PayrollRunId) REFERENCES dbo.PayrollRun(Id),
    CONSTRAINT FK_PayrollLine_EmployeeId FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(Id),
    CONSTRAINT FK_PayrollLine_CostCenterId FOREIGN KEY (CostCenterId) REFERENCES dbo.CostCenter(Id),
    CONSTRAINT FK_PayrollLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PayrollLine
    ON dbo.PayrollLine (PayrollRunId, EmployeeId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PayrollLine_Employee ON dbo.PayrollLine (EmployeeId);
CREATE NONCLUSTERED INDEX IX_PayrollLine_CostCenter ON dbo.PayrollLine (CostCenterId);
GO
