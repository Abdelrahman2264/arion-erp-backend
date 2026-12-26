SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: no IsDeleted, no update columns, no RowVersion
CREATE TABLE dbo.ReconciliationItem (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    BankReconciliationId BIGINT        NOT NULL,
    ItemType             NVARCHAR(18)  NOT NULL,
    PaymentId            BIGINT        NOT NULL,
    Amount               DECIMAL(18,2) NOT NULL,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_ReconciliationItem_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,

    CONSTRAINT PK_ReconciliationItem PRIMARY KEY (Id),
    CONSTRAINT CK_ReconciliationItem_ItemType CHECK (ItemType IN ('OutstandingPayment','DepositInTransit')),
    CONSTRAINT FK_ReconciliationItem_BankReconciliationId FOREIGN KEY (BankReconciliationId) REFERENCES dbo.BankReconciliation(Id),
    CONSTRAINT FK_ReconciliationItem_PaymentId FOREIGN KEY (PaymentId) REFERENCES dbo.Payment(Id),
    CONSTRAINT FK_ReconciliationItem_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_ReconciliationItem
    ON dbo.ReconciliationItem (BankReconciliationId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ReconciliationItem_Payment ON dbo.ReconciliationItem (PaymentId);
GO
