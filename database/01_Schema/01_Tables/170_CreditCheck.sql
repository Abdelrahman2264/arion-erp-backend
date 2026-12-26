SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: no IsDeleted, no update columns, no RowVersion
CREATE TABLE dbo.CreditCheck (
    Id                  BIGINT        NOT NULL IDENTITY(1,1),
    SalesOrderId        BIGINT        NOT NULL,
    CheckedAt           DATETIME2(3)  NOT NULL,
    HasOverdueInvoice   BIT           NOT NULL,
    OpenReceivablesBase DECIMAL(18,2) NOT NULL,
    OrderValueBase      DECIMAL(18,2) NOT NULL,
    CreditLimitBase     DECIMAL(18,2) NOT NULL,
    Outcome             NVARCHAR(4)   NOT NULL,
    FailureReason       NVARCHAR(200) NULL,
    CreatedAt           DATETIME2(3)  NOT NULL CONSTRAINT DF_CreditCheck_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById         BIGINT        NOT NULL,

    CONSTRAINT PK_CreditCheck PRIMARY KEY (Id),
    CONSTRAINT CK_CreditCheck_Outcome CHECK (Outcome IN ('Pass','Fail')),
    CONSTRAINT FK_CreditCheck_SalesOrderId FOREIGN KEY (SalesOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_CreditCheck_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_CreditCheck_Order
    ON dbo.CreditCheck (SalesOrderId, CheckedAt);
GO
