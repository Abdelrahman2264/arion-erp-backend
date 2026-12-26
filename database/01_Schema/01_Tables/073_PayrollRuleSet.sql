SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PayrollRuleSet_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- TRIGGER: approved rule sets must not overlap in time, and the preparer cannot approve
CREATE TABLE dbo.PayrollRuleSet (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    Code                 NVARCHAR(30)  NOT NULL,
    Name                 NVARCHAR(100) NOT NULL,
    EffectiveFrom        DATE          NOT NULL,
    EffectiveTo          DATE          NULL,
    StandardDailyHours   DECIMAL(4,2)  NOT NULL,
    WorkingDaysPerMonth  TINYINT       NOT NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    ApprovedAt           DATETIME2(3)  NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_PayrollRuleSet_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_PayrollRuleSet_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_PayrollRuleSet_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_PayrollRuleSet PRIMARY KEY (Id),
    CONSTRAINT FK_PayrollRuleSet_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PayrollRuleSet_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PayrollRuleSet_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollRuleSet_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollRuleSet_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PayrollRuleSet_Code
    ON dbo.PayrollRuleSet (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PayrollRuleSet_StatusDocumentTypeId_StatusId ON dbo.PayrollRuleSet (StatusDocumentTypeId, StatusId);
GO
