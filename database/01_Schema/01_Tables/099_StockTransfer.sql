SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_StockTransfer_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Draft, Posted, Cancelled
CREATE TABLE dbo.StockTransfer (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    TransferNumber       NVARCHAR(30) NOT NULL,
    FromWarehouseId      BIGINT       NOT NULL,
    ToWarehouseId        BIGINT       NOT NULL,
    FromFactoryId        BIGINT       NOT NULL,
    ToFactoryId          BIGINT       NOT NULL,
    TransferDate         DATE         NOT NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_StockTransfer_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_StockTransfer_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_StockTransfer_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_StockTransfer PRIMARY KEY (Id),
    CONSTRAINT CK_StockTransfer CHECK (FromWarehouseId <> ToWarehouseId),
    CONSTRAINT FK_StockTransfer_FromWarehouseId FOREIGN KEY (FromWarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StockTransfer_ToWarehouseId FOREIGN KEY (ToWarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StockTransfer_FromFactoryId FOREIGN KEY (FromFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_StockTransfer_ToFactoryId FOREIGN KEY (ToFactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_StockTransfer_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_StockTransfer_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_StockTransfer_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockTransfer_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockTransfer_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StockTransfer_Number
    ON dbo.StockTransfer (TransferNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockTransfer_FromWarehouse ON dbo.StockTransfer (FromWarehouseId);
CREATE NONCLUSTERED INDEX IX_StockTransfer_ToWarehouse ON dbo.StockTransfer (ToWarehouseId);
CREATE NONCLUSTERED INDEX IX_StockTransfer_FromFactory ON dbo.StockTransfer (FromFactoryId);
CREATE NONCLUSTERED INDEX IX_StockTransfer_ToFactory ON dbo.StockTransfer (ToFactoryId);
CREATE NONCLUSTERED INDEX IX_StockTransfer_StatusDocumentTypeId_StatusId ON dbo.StockTransfer (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_StockTransfer_TransferDate ON dbo.StockTransfer (TransferDate);
GO
