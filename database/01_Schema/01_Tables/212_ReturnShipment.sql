SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ADD LATER: FK_ReturnShipment_SupplierReturnId -> SupplierReturn(Id) (AFTER TABLE 230)
-- CK_ReturnShipment_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Scheduled, InTransit, Completed, Failed, Cancelled
CREATE TABLE dbo.ReturnShipment (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    ShipmentNumber       NVARCHAR(30) NOT NULL,
    ShipmentType         NVARCHAR(14) NOT NULL,
    CustomerReturnId     BIGINT       NULL,
    SupplierReturnId     BIGINT       NULL,  -- FK to SupplierReturn added later
    FactoryId            BIGINT       NOT NULL,
    AddressId            BIGINT       NULL,  -- Pickup or supplier address
    CarrierId            BIGINT       NULL,
    VehicleId            BIGINT       NULL,
    DriverId             BIGINT       NULL,
    ScheduledDate        DATE         NULL,
    PickedUpAt           DATETIME2(3) NULL,
    CompletedAt          DATETIME2(3) NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_ReturnShipment_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_ReturnShipment_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_ReturnShipment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_ReturnShipment PRIMARY KEY (Id),
    CONSTRAINT CK_ReturnShipment CHECK (
        (ShipmentType = 'CustomerPickup' AND CustomerReturnId IS NOT NULL AND SupplierReturnId IS NULL)
        OR (ShipmentType = 'SupplierReturn' AND SupplierReturnId IS NOT NULL AND CustomerReturnId IS NULL)),
    CONSTRAINT CK_ReturnShipment_ShipmentType CHECK (ShipmentType IN ('CustomerPickup','SupplierReturn')),
    CONSTRAINT FK_ReturnShipment_CustomerReturnId FOREIGN KEY (CustomerReturnId) REFERENCES dbo.CustomerReturn(Id),
    CONSTRAINT FK_ReturnShipment_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_ReturnShipment_AddressId FOREIGN KEY (AddressId) REFERENCES dbo.Address(Id),
    CONSTRAINT FK_ReturnShipment_CarrierId FOREIGN KEY (CarrierId) REFERENCES dbo.Carrier(Id),
    CONSTRAINT FK_ReturnShipment_VehicleId FOREIGN KEY (VehicleId) REFERENCES dbo.Vehicle(Id),
    CONSTRAINT FK_ReturnShipment_DriverId FOREIGN KEY (DriverId) REFERENCES dbo.Driver(Id),
    CONSTRAINT FK_ReturnShipment_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ReturnShipment_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_ReturnShipment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReturnShipment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReturnShipment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ReturnShipment_Number
    ON dbo.ReturnShipment (ShipmentNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ReturnShipment_CustomerReturn ON dbo.ReturnShipment (CustomerReturnId) WHERE CustomerReturnId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ReturnShipment_Factory ON dbo.ReturnShipment (FactoryId);
CREATE NONCLUSTERED INDEX IX_ReturnShipment_Address ON dbo.ReturnShipment (AddressId) WHERE AddressId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ReturnShipment_Carrier ON dbo.ReturnShipment (CarrierId) WHERE CarrierId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ReturnShipment_Vehicle ON dbo.ReturnShipment (VehicleId) WHERE VehicleId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ReturnShipment_Driver ON dbo.ReturnShipment (DriverId) WHERE DriverId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ReturnShipment_StatusDocumentTypeId_StatusId ON dbo.ReturnShipment (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_ReturnShipment_SupplierReturn ON dbo.ReturnShipment (SupplierReturnId) WHERE SupplierReturnId IS NOT NULL;
GO
