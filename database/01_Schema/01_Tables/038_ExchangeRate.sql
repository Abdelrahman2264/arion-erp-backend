SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ExchangeRate (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    CurrencyId  BIGINT        NOT NULL,
    RateDate    DATE          NOT NULL,
    RateToBase  DECIMAL(18,8) NOT NULL,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_ExchangeRate_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_ExchangeRate_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_ExchangeRate PRIMARY KEY (Id),
    CONSTRAINT FK_ExchangeRate_CurrencyId FOREIGN KEY (CurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_ExchangeRate_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ExchangeRate_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ExchangeRate_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ExchangeRate_CurrenctId_RateDate
    ON dbo.ExchangeRate (CurrencyId, RateDate)
    WHERE IsDeleted = 0;
GO
