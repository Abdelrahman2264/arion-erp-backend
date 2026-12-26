SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_PoShipment_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Pending, InTransit, Delivered, Cancelled
-- A shipment is late when ExpectedDate has passed and the status is not Delivered
CREATE TABLE dbo.PoShipment (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    PurchaseOrderId      BIGINT        NOT NULL,
    ShipmentReference    NVARCHAR(60)  NULL,
    ExpectedDate         DATE          NOT NULL,
    ActualDispatchDate   DATE          NULL,
    CarrierNote          NVARCHAR(100) NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_PoShipment_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_PoShipment_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_PoShipment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_PoShipment PRIMARY KEY (Id),
    CONSTRAINT FK_PoShipment_PurchaseOrderId FOREIGN KEY (PurchaseOrderId) REFERENCES dbo.PurchaseOrder(Id),
    CONSTRAINT FK_PoShipment_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PoShipment_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_PoShipment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PoShipment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PoShipment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_PoShipment_Order
    ON dbo.PoShipment (PurchaseOrderId, ExpectedDate);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PoShipment_StatusDocumentTypeId_StatusId ON dbo.PoShipment (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_PoShipment_ShipmentReference ON dbo.PoShipment (ShipmentReference);
GO
