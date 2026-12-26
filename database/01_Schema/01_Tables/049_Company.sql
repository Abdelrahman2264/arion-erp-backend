SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Company (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    LegalName            NVARCHAR(200) NOT NULL,
    TradeName            NVARCHAR(200) NULL,
    TaxNumber            NVARCHAR(50)  NOT NULL,
    CommercialRegisterNo NVARCHAR(50)  NULL,
    AddressId            BIGINT        NULL,
    Phone                NVARCHAR(30)  NULL,
    Email                NVARCHAR(256) NULL,
    LogoAttachmentId     BIGINT        NULL,
    IsActive             BIT           NOT NULL CONSTRAINT DF_Company_IsActive DEFAULT 1,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_Company_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_Company_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_Company_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_Company PRIMARY KEY (Id),
    CONSTRAINT FK_Company_AddressId FOREIGN KEY (AddressId) REFERENCES dbo.Address(Id),
    CONSTRAINT FK_Company_LogoAttachmentId FOREIGN KEY (LogoAttachmentId) REFERENCES dbo.Attachment(Id),
    CONSTRAINT FK_Company_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Company_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Company_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Company_Address ON dbo.Company (AddressId) WHERE AddressId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Company_LogoAttachment ON dbo.Company (LogoAttachmentId) WHERE LogoAttachmentId IS NOT NULL;
GO
