SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Warehouse (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    FactoryId   BIGINT        NOT NULL,
    Code        NVARCHAR(20)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    AddressId   BIGINT        NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_Warehouse_IsActive DEFAULT 1,
    IsSimulated BIT           NOT NULL CONSTRAINT DF_Warehouse_IsSimulated DEFAULT 0,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_Warehouse_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_Warehouse_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_Warehouse PRIMARY KEY (Id),
    CONSTRAINT FK_Warehouse_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Warehouse_AddressId FOREIGN KEY (AddressId) REFERENCES dbo.Address(Id),
    CONSTRAINT FK_Warehouse_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Warehouse_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Warehouse_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Warehouse
    ON dbo.Warehouse (FactoryId, Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Warehouse_Address ON dbo.Warehouse (AddressId) WHERE AddressId IS NOT NULL;
GO
