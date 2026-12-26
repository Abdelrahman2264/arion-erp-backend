SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StatementSignOff (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    PeriodClosingId BIGINT        NOT NULL,
    StatementType   NVARCHAR(15)  NOT NULL,
    SignedOffById   BIGINT        NOT NULL,
    SignedOffAt     DATETIME2(3)  NOT NULL,
    Notes           NVARCHAR(300) NULL,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_StatementSignOff_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_StatementSignOff_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_StatementSignOff PRIMARY KEY (Id),
    CONSTRAINT CK_StatementSignOff_StatementType CHECK (StatementType IN ('TrialBalance','IncomeStatement','BalanceSheet')),
    CONSTRAINT FK_StatementSignOff_PeriodClosingId FOREIGN KEY (PeriodClosingId) REFERENCES dbo.PeriodClosing(Id),
    CONSTRAINT FK_StatementSignOff_SignedOffById FOREIGN KEY (SignedOffById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementSignOff_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementSignOff_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatementSignOff_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StatementSignOff
    ON dbo.StatementSignOff (PeriodClosingId, StatementType)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StatementSignOff_SignedOffBy ON dbo.StatementSignOff (SignedOffById);
GO
