SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SupplierAddress (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    SupplierId  BIGINT        NOT NULL,
    AddressId   BIGINT        NOT NULL,
    Label       NVARCHAR(100) NULL,
    IsDefault   BIT           NOT NULL,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_SupplierAddress_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_SupplierAddress_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_SupplierAddress PRIMARY KEY (Id),
    CONSTRAINT FK_SupplierAddress_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_SupplierAddress_AddressId FOREIGN KEY (AddressId) REFERENCES dbo.Address(Id),
    CONSTRAINT FK_SupplierAddress_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierAddress_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierAddress_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SupplierAddress_SupplierId_AddressId
    ON dbo.SupplierAddress (SupplierId, AddressId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierAddress_Address ON dbo.SupplierAddress (AddressId);
GO
