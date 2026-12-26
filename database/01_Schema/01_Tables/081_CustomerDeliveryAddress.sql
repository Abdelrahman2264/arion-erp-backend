SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.CustomerDeliveryAddress (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    CustomerCompanyId BIGINT        NOT NULL,
    AddressId         BIGINT        NOT NULL,
    Label             NVARCHAR(100) NULL,
    IsDefault         BIT           NOT NULL,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_CustomerDeliveryAddress_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_CustomerDeliveryAddress_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_CustomerDeliveryAddress PRIMARY KEY (Id),
    CONSTRAINT FK_CustomerDeliveryAddress_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_CustomerDeliveryAddress_AddressId FOREIGN KEY (AddressId) REFERENCES dbo.Address(Id),
    CONSTRAINT FK_CustomerDeliveryAddress_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerDeliveryAddress_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerDeliveryAddress_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_CustomerDeliveryAddress_CustomerCompany ON dbo.CustomerDeliveryAddress (CustomerCompanyId);
CREATE NONCLUSTERED INDEX IX_CustomerDeliveryAddress_Address ON dbo.CustomerDeliveryAddress (AddressId);
GO
