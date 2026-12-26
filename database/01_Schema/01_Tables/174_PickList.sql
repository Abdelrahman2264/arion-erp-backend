SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PickList_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, Picked, Cancelled
CREATE TABLE dbo.PickList (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    PickNumber           NVARCHAR(30) NOT NULL,
    SalesOrderId         BIGINT       NOT NULL,
    WarehouseId          BIGINT       NOT NULL,
    FactoryId            BIGINT       NOT NULL,
    PickedAt             DATETIME2(3) NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_PickList_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_PickList_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_PickList_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_PickList PRIMARY KEY (Id),
    CONSTRAINT FK_PickList_SalesOrderId FOREIGN KEY (SalesOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_PickList_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_PickList_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_PickList_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PickList_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PickList_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PickList_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PickList_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PickList_Number
    ON dbo.PickList (PickNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PickList_SalesOrder ON dbo.PickList (SalesOrderId);
CREATE NONCLUSTERED INDEX IX_PickList_Warehouse ON dbo.PickList (WarehouseId);
CREATE NONCLUSTERED INDEX IX_PickList_Factory ON dbo.PickList (FactoryId);
CREATE NONCLUSTERED INDEX IX_PickList_StatusDocumentTypeId_StatusId ON dbo.PickList (StatusDocumentTypeId, StatusId);
GO
