SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: brackets of the same PayrollRuleSetId + Basis must not overlap
CREATE TABLE dbo.TaxBracket (
    Id               BIGINT        NOT NULL IDENTITY(1,1),
    PayrollRuleSetId BIGINT        NOT NULL,
    BracketNo        INT           NOT NULL,
    Basis            NVARCHAR(7)   NOT NULL,
    FromAmount       DECIMAL(18,2) NOT NULL,
    ToAmount         DECIMAL(18,2) NULL,  -- NULL for the top bracket
    RatePercent      DECIMAL(9,4)  NOT NULL,
    IsDeleted        BIT           NOT NULL CONSTRAINT DF_TaxBracket_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_TaxBracket_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT        NOT NULL,
    UpdatedAt        DATETIME2(3)  NULL,
    UpdatedById      BIGINT        NULL,
    RowVersion       ROWVERSION    NOT NULL,
    DeletedAt        DATETIME2(3)  NULL,
    DeletedById      BIGINT        NULL,

    CONSTRAINT PK_TaxBracket PRIMARY KEY (Id),
    CONSTRAINT CK_TaxBracket_Basis CHECK (Basis IN ('Monthly','Annual')),
    CONSTRAINT CK_TaxBracket_ToAmount CHECK (ToAmount IS NULL OR ToAmount > FromAmount),
    CONSTRAINT FK_TaxBracket_PayrollRuleSetId FOREIGN KEY (PayrollRuleSetId) REFERENCES dbo.PayrollRuleSet(Id),
    CONSTRAINT FK_TaxBracket_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxBracket_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxBracket_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TaxBracket
    ON dbo.TaxBracket (PayrollRuleSetId, Basis, BracketNo)
    WHERE IsDeleted = 0;
GO
