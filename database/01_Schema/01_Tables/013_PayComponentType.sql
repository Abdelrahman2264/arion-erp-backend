SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PayComponentType (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(30)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    Category    NVARCHAR(9)   NOT NULL,
    IsTaxable   BIT           NOT NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_PayComponentType_IsActive DEFAULT 1,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_PayComponentType_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_PayComponentType_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_PayComponentType PRIMARY KEY (Id),
    CONSTRAINT CK_PayComponentType_Category CHECK (Category IN ('Allowance','Deduction')),
    CONSTRAINT FK_PayComponentType_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayComponentType_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PayComponentType_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PayComponentType_Code
    ON dbo.PayComponentType (Code)
    WHERE IsDeleted = 0;
GO
