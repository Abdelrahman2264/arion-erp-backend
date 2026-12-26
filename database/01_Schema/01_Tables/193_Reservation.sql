SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ADD LATER: FK_Reservation_ConsumedByIssueLineId -> StockIssueLine(Id) (AFTER TABLE 219)
-- CK_Reservation_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Active, Released, Consumed
CREATE TABLE dbo.Reservation (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    MaterialRequirementId BIGINT        NULL,
    ItemId                BIGINT        NOT NULL,
    StockBatchId          BIGINT        NULL,
    WarehouseId           BIGINT        NOT NULL,
    Quantity              DECIMAL(18,3) NOT NULL,
    StatusDocumentTypeId  BIGINT        NOT NULL,
    StatusId              BIGINT        NOT NULL,
    ReleasedAt            DATETIME2(3)  NULL,
    ConsumedByIssueLineId BIGINT        NULL,  -- FK to StockIssueLine added later
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_Reservation_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_Reservation_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_Reservation PRIMARY KEY (Id),
    CONSTRAINT FK_Reservation_MaterialRequirementId FOREIGN KEY (MaterialRequirementId) REFERENCES dbo.MaterialRequirement(Id),
    CONSTRAINT FK_Reservation_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_Reservation_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_Reservation_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_Reservation_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Reservation_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Reservation_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Reservation_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Reservation_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_Reservation_Requirement
    ON dbo.Reservation (MaterialRequirementId, StatusId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Reservation_Item ON dbo.Reservation (ItemId);
CREATE NONCLUSTERED INDEX IX_Reservation_StockBatch ON dbo.Reservation (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Reservation_Warehouse ON dbo.Reservation (WarehouseId);
CREATE NONCLUSTERED INDEX IX_Reservation_StatusDocumentTypeId_StatusId ON dbo.Reservation (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_Reservation_ConsumedByIssueLine ON dbo.Reservation (ConsumedByIssueLineId) WHERE ConsumedByIssueLineId IS NOT NULL;
GO
