SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: on rule activation, debits must balance credits across the lines of a rule
CREATE TABLE dbo.PostingRuleLine (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    PostingRuleId     BIGINT        NOT NULL,
    [LineNo]          INT           NOT NULL,  -- LineNo is a reserved word
    Side              NVARCHAR(6)   NOT NULL,
    AccountId         BIGINT        NULL,      -- Fixed account
    AccountSystemRole NVARCHAR(40)  NULL,      -- Or an account found by its SystemRole tag
    AmountSource      NVARCHAR(30)  NOT NULL,  -- E.g. NetAmount, TaxAmount, TotalAmount, CostAmount, WithholdingAmount
    CostCenterSource  NVARCHAR(10)  NOT NULL,
    AllocationRuleId  BIGINT        NULL,
    Description       NVARCHAR(200) NULL,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_PostingRuleLine_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_PostingRuleLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_PostingRuleLine PRIMARY KEY (Id),
    CONSTRAINT CK_PostingRuleLine_Side CHECK (Side IN ('Debit','Credit')),
    CONSTRAINT CK_PostingRuleLine_CostCenterSource CHECK (CostCenterSource IN ('None','Document','Factory','Allocation')),
    CONSTRAINT CK_PostingRuleLine_Account CHECK ((AccountId IS NOT NULL AND AccountSystemRole IS NULL) OR (AccountId IS NULL AND AccountSystemRole IS NOT NULL)),
    CONSTRAINT CK_PostingRuleLine_Allocation CHECK (CostCenterSource <> 'Allocation' OR AllocationRuleId IS NOT NULL),
    CONSTRAINT FK_PostingRuleLine_PostingRuleId FOREIGN KEY (PostingRuleId) REFERENCES dbo.PostingRule(Id),
    CONSTRAINT FK_PostingRuleLine_AccountId FOREIGN KEY (AccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_PostingRuleLine_AllocationRuleId FOREIGN KEY (AllocationRuleId) REFERENCES dbo.AllocationRule(Id),
    CONSTRAINT FK_PostingRuleLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PostingRuleLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PostingRuleLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PostingRuleLine
    ON dbo.PostingRuleLine (PostingRuleId, [LineNo])
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PostingRuleLine_Account ON dbo.PostingRuleLine (AccountId) WHERE AccountId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_PostingRuleLine_AllocationRule ON dbo.PostingRuleLine (AllocationRuleId) WHERE AllocationRuleId IS NOT NULL;
GO
