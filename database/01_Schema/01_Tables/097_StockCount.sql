SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_StockCount_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, Counted, Closed
CREATE TABLE dbo.StockCount (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    CountNumber          NVARCHAR(30) NOT NULL,
    WarehouseId          BIGINT       NOT NULL,
    FactoryId            BIGINT       NOT NULL,
    CountDate            DATE         NOT NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_StockCount_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_StockCount_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_StockCount_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_StockCount PRIMARY KEY (Id),
    CONSTRAINT FK_StockCount_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_StockCount_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_StockCount_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_StockCount_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_StockCount_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockCount_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockCount_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StockCount_Number
    ON dbo.StockCount (CountNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockCount_Warehouse ON dbo.StockCount (WarehouseId);
CREATE NONCLUSTERED INDEX IX_StockCount_Factory ON dbo.StockCount (FactoryId);
CREATE NONCLUSTERED INDEX IX_StockCount_StatusDocumentTypeId_StatusId ON dbo.StockCount (StatusDocumentTypeId, StatusId);
GO
