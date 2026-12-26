SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StorageLocation (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    WarehouseId BIGINT        NOT NULL,
    Code        NVARCHAR(30)  NOT NULL,
    Name        NVARCHAR(100) NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_StorageLocation_IsActive DEFAULT 1,
    IsSimulated BIT           NOT NULL CONSTRAINT DF_StorageLocation_IsSimulated DEFAULT 0,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_StorageLocation_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_StorageLocation_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_StorageLocation PRIMARY KEY (Id),
    CONSTRAINT FK_StorageLocation_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StorageLocation_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StorageLocation_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StorageLocation_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StorageLocation
    ON dbo.StorageLocation (WarehouseId, Code)
    WHERE IsDeleted = 0;
GO
