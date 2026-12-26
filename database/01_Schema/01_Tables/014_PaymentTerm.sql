SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PaymentTerm (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(20)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    TermType    NVARCHAR(10)  NOT NULL,
    DueDays     INT           NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_PaymentTerm_IsActive DEFAULT 1,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_PaymentTerm_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_PaymentTerm_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_PaymentTerm PRIMARY KEY (Id),
    CONSTRAINT CK_PaymentTerm_TermType CHECK (TermType IN ('Upfront','OnDelivery','Credit')),
    CONSTRAINT CK_PaymentTerm_Days CHECK (TermType <> 'Credit' OR DueDays IS NOT NULL),
    CONSTRAINT FK_PaymentTerm_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PaymentTerm_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PaymentTerm_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PaymentTerm_Code
    ON dbo.PaymentTerm (Code)
    WHERE IsDeleted = 0;
GO
