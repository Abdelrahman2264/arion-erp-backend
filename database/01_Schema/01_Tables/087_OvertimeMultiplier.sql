SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.OvertimeMultiplier (
    Id               BIGINT       NOT NULL IDENTITY(1,1),
    PayrollRuleSetId BIGINT       NOT NULL,
    OvertimeKind     NVARCHAR(8)  NOT NULL,
    Multiplier       DECIMAL(5,2) NOT NULL,
    IsDeleted        BIT          NOT NULL CONSTRAINT DF_OvertimeMultiplier_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3) NOT NULL CONSTRAINT DF_OvertimeMultiplier_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT       NOT NULL,
    UpdatedAt        DATETIME2(3) NULL,
    UpdatedById      BIGINT       NULL,
    RowVersion       ROWVERSION   NOT NULL,
    DeletedAt        DATETIME2(3) NULL,
    DeletedById      BIGINT       NULL,

    CONSTRAINT PK_OvertimeMultiplier PRIMARY KEY (Id),
    CONSTRAINT CK_OvertimeMultiplier_OvertimeKind CHECK (OvertimeKind IN ('Weekday','Weekend','Holiday')),
    CONSTRAINT CK_OvertimeMultiplier_Multiplier CHECK (Multiplier >= 1),
    CONSTRAINT FK_OvertimeMultiplier_PayrollRuleSetId FOREIGN KEY (PayrollRuleSetId) REFERENCES dbo.PayrollRuleSet(Id),
    CONSTRAINT FK_OvertimeMultiplier_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_OvertimeMultiplier_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_OvertimeMultiplier_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_OvertimeMultiplier
    ON dbo.OvertimeMultiplier (PayrollRuleSetId, OvertimeKind)
    WHERE IsDeleted = 0;
GO
