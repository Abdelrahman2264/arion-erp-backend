SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.BankAccount (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    Name            NVARCHAR(100) NOT NULL,
    BankName        NVARCHAR(100) NOT NULL,
    AccountNumber   NVARCHAR(50)  NOT NULL,
    Iban            NVARCHAR(40)  NULL,
    CurrencyId      BIGINT        NOT NULL,
    LedgerAccountId BIGINT        NOT NULL,
    IsActive        BIT           NOT NULL CONSTRAINT DF_BankAccount_IsActive DEFAULT 1,
    IsSimulated     BIT           NOT NULL CONSTRAINT DF_BankAccount_IsSimulated DEFAULT 0,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_BankAccount_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_BankAccount_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_BankAccount PRIMARY KEY (Id),
    CONSTRAINT FK_BankAccount_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_BankAccount_LedgerAccountId FOREIGN KEY (LedgerAccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_BankAccount_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BankAccount_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BankAccount_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_BankAccount_LedgerAccount ON dbo.BankAccount (LedgerAccountId);
CREATE NONCLUSTERED INDEX IX_BankAccount_AccountNumber ON dbo.BankAccount (AccountNumber);
CREATE NONCLUSTERED INDEX IX_BankAccount_Currency ON dbo.BankAccount (CurrencyId);
GO
