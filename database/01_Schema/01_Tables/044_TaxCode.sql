SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TaxCode (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    Code            NVARCHAR(20)  NOT NULL,
    Name            NVARCHAR(100) NOT NULL,
    TaxType         NVARCHAR(10)  NOT NULL,
    OutputAccountId BIGINT        NULL,
    InputAccountId  BIGINT        NULL,
    IsActive        BIT           NOT NULL CONSTRAINT DF_TaxCode_IsActive DEFAULT 1,
    IsSimulated     BIT           NOT NULL CONSTRAINT DF_TaxCode_IsSimulated DEFAULT 0,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_TaxCode_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_TaxCode_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_TaxCode PRIMARY KEY (Id),
    CONSTRAINT CK_TaxCode_TaxType CHECK (TaxType IN ('Sales','Purchase','Both')),
    CONSTRAINT FK_TaxCode_OutputAccountId FOREIGN KEY (OutputAccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_TaxCode_InputAccountId FOREIGN KEY (InputAccountId) REFERENCES dbo.Account(Id),
    CONSTRAINT FK_TaxCode_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxCode_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxCode_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TaxCode_Code
    ON dbo.TaxCode (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TaxCode_OutputAccount ON dbo.TaxCode (OutputAccountId) WHERE OutputAccountId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TaxCode_InputAccount ON dbo.TaxCode (InputAccountId) WHERE InputAccountId IS NOT NULL;
GO
