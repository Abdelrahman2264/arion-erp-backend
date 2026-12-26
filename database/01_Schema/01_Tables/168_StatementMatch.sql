SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: active matches on a line must not exceed its absolute amount, and the payment must belong to the statement's bank account
CREATE TABLE dbo.StatementMatch (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    StatementLineId BIGINT        NOT NULL,
    PaymentId       BIGINT        NOT NULL,
    MatchedAmount   DECIMAL(18,2) NOT NULL,
    MatchMethod     NVARCHAR(6)   NOT NULL,
    MatchedById     BIGINT        NOT NULL,  -- System account for automatic matches
    MatchedAt       DATETIME2(3)  NOT NULL,
    UnmatchedAt     DATETIME2(3)  NULL,
    UnmatchedById   BIGINT        NULL,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_StatementMatch_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_StatementMatch_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_StatementMatch PRIMARY KEY (Id),
    CONSTRAINT CK_StatementMatch_MatchedAmount CHECK (MatchedAmount > 0),
    CONSTRAINT CK_StatementMatch_MatchMethod CHECK (MatchMethod IN ('Auto','Manual','Split')),
    CONSTRAINT FK_StatementMatch_StatementLineId FOREIGN KEY (StatementLineId) REFERENCES dbo.StatementLine(Id),
    CONSTRAINT FK_StatementMatch_PaymentId FOREIGN KEY (PaymentId) REFERENCES dbo.Payment(Id),
    CONSTRAINT FK_StatementMatch_MatchedById FOREIGN KEY (MatchedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementMatch_UnmatchedById FOREIGN KEY (UnmatchedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementMatch_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementMatch_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementMatch_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StatementMatch_Active
    ON dbo.StatementMatch (StatementLineId, PaymentId)
    WHERE UnmatchedAt IS NULL AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StatementMatch_StatementLine ON dbo.StatementMatch (StatementLineId);
CREATE NONCLUSTERED INDEX IX_StatementMatch_Payment ON dbo.StatementMatch (PaymentId);
CREATE NONCLUSTERED INDEX IX_StatementMatch_MatchedBy ON dbo.StatementMatch (MatchedById);
CREATE NONCLUSTERED INDEX IX_StatementMatch_UnmatchedBy ON dbo.StatementMatch (UnmatchedById) WHERE UnmatchedById IS NOT NULL;
GO
