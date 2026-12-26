SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PayrollLineItem (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    PayrollLineId      BIGINT        NOT NULL,
    PayComponentTypeId BIGINT        NULL,
    ItemKind           NVARCHAR(10)  NOT NULL,
    Description        NVARCHAR(150) NOT NULL,
    AmountBase         DECIMAL(18,2) NOT NULL,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_PayrollLineItem_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_PayrollLineItem_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_PayrollLineItem PRIMARY KEY (Id),
    CONSTRAINT CK_PayrollLineItem_ItemKind CHECK (ItemKind IN ('Earning','Deduction','Tax','Insurance','Employer')),
    CONSTRAINT FK_PayrollLineItem_PayrollLineId FOREIGN KEY (PayrollLineId) REFERENCES dbo.PayrollLine(Id),
    CONSTRAINT FK_PayrollLineItem_PayComponentTypeId FOREIGN KEY (PayComponentTypeId) REFERENCES dbo.PayComponentType(Id),
    CONSTRAINT FK_PayrollLineItem_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollLineItem_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayrollLineItem_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PayrollLineItem_PayrollLine ON dbo.PayrollLineItem (PayrollLineId);
CREATE NONCLUSTERED INDEX IX_PayrollLineItem_PayComponentType ON dbo.PayrollLineItem (PayComponentTypeId) WHERE PayComponentTypeId IS NOT NULL;
GO
