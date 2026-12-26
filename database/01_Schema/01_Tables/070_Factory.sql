SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Factory (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    CompanyId   BIGINT        NOT NULL,
    Code        NVARCHAR(20)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    AddressId   BIGINT        NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_Factory_IsActive DEFAULT 1,
    IsSimulated BIT           NOT NULL CONSTRAINT DF_Factory_IsSimulated DEFAULT 0,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_Factory_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_Factory_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_Factory PRIMARY KEY (Id),
    CONSTRAINT FK_Factory_CompanyId FOREIGN KEY (CompanyId) REFERENCES dbo.Company(Id),
    CONSTRAINT FK_Factory_AddressId FOREIGN KEY (AddressId) REFERENCES dbo.Address(Id),
    CONSTRAINT FK_Factory_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Factory_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Factory_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Factory_Code
    ON dbo.Factory (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Factory_Company ON dbo.Factory (CompanyId);
CREATE NONCLUSTERED INDEX IX_Factory_Address ON dbo.Factory (AddressId) WHERE AddressId IS NOT NULL;
GO
