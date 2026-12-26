SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SupplierContact (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    SupplierId  BIGINT        NOT NULL,
    FullName    NVARCHAR(150) NOT NULL,
    Email       NVARCHAR(256) NULL,
    Phone       NVARCHAR(30)  NULL,
    IsPrimary   BIT           NOT NULL,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_SupplierContact_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_SupplierContact_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_SupplierContact PRIMARY KEY (Id),
    CONSTRAINT FK_SupplierContact_SupplierId FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(Id),
    CONSTRAINT FK_SupplierContact_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierContact_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierContact_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierContact_Supplier ON dbo.SupplierContact (SupplierId);
CREATE NONCLUSTERED INDEX IX_SupplierContact_Email ON dbo.SupplierContact (Email);
GO
