SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.InsuranceRate (
    Id                  BIGINT        NOT NULL IDENTITY(1,1),
    PayrollRuleSetId    BIGINT        NOT NULL,
    EmployeeRatePercent DECIMAL(9,4)  NOT NULL,
    EmployerRatePercent DECIMAL(9,4)  NOT NULL,
    MinBase             DECIMAL(18,2) NULL,
    MaxBase             DECIMAL(18,2) NULL,
    IsDeleted           BIT           NOT NULL CONSTRAINT DF_InsuranceRate_IsDeleted DEFAULT 0,
    CreatedAt           DATETIME2(3)  NOT NULL CONSTRAINT DF_InsuranceRate_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById         BIGINT        NOT NULL,
    UpdatedAt           DATETIME2(3)  NULL,
    UpdatedById         BIGINT        NULL,
    RowVersion          ROWVERSION    NOT NULL,
    DeletedAt           DATETIME2(3)  NULL,
    DeletedById         BIGINT        NULL,

    CONSTRAINT PK_InsuranceRate PRIMARY KEY (Id),
    CONSTRAINT CK_InsuranceRate_EmployeeRatePercent CHECK (EmployeeRatePercent BETWEEN 0 AND 100),
    CONSTRAINT CK_InsuranceRate_EmployerRatePercent CHECK (EmployerRatePercent BETWEEN 0 AND 100),
    CONSTRAINT FK_InsuranceRate_PayrollRuleSetId FOREIGN KEY (PayrollRuleSetId) REFERENCES dbo.PayrollRuleSet(Id),
    CONSTRAINT FK_InsuranceRate_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_InsuranceRate_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_InsuranceRate_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_InsuranceRate
    ON dbo.InsuranceRate (PayrollRuleSetId)
    WHERE IsDeleted = 0;
GO
