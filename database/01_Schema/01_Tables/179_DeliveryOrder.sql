SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_DeliveryOrder_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: ToSchedule, Scheduled, OutForDelivery, Delivered, Failed, Rescheduled, ReturnedToWarehouse, Cancelled
-- Failed attempts are stored as DeliveryAttempt rows, not as extra deliveries
CREATE TABLE dbo.DeliveryOrder (
    Id                        BIGINT        NOT NULL IDENTITY(1,1),
    DeliveryNumber            NVARCHAR(30)  NOT NULL,
    SalesOrderId              BIGINT        NOT NULL,  -- One delivery per sales order
    PickListId                BIGINT        NULL,
    CustomerDeliveryAddressId BIGINT        NOT NULL,
    FactoryId                 BIGINT        NOT NULL,  -- Dispatching factory
    PackedAt                  DATETIME2(3)  NULL,
    PackedById                BIGINT        NULL,      -- Logistics officer
    ScheduledDate             DATE          NULL,
    TimeSlotStart             TIME(0)       NULL,
    TimeSlotEnd               TIME(0)       NULL,
    CarrierId                 BIGINT        NULL,
    VehicleId                 BIGINT        NULL,
    DriverId                  BIGINT        NULL,
    DispatchedAt              DATETIME2(3)  NULL,
    DeliveredAt               DATETIME2(3)  NULL,
    DeliveryCost              DECIMAL(18,2) NULL,
    DeliveryCostCurrencyId    BIGINT        NULL,
    DeliveryCostBase          DECIMAL(18,2) NULL,      -- Sent to finance
    StatusDocumentTypeId      BIGINT        NOT NULL,
    StatusId                  BIGINT        NOT NULL,
    Notes                     NVARCHAR(500) NULL,
    IsSimulated               BIT           NOT NULL CONSTRAINT DF_DeliveryOrder_IsSimulated DEFAULT 0,
    IsDeleted                 BIT           NOT NULL CONSTRAINT DF_DeliveryOrder_IsDeleted DEFAULT 0,
    CreatedAt                 DATETIME2(3)  NOT NULL CONSTRAINT DF_DeliveryOrder_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById               BIGINT        NOT NULL,
    UpdatedAt                 DATETIME2(3)  NULL,
    UpdatedById               BIGINT        NULL,
    RowVersion                ROWVERSION    NOT NULL,
    DeletedAt                 DATETIME2(3)  NULL,
    DeletedById               BIGINT        NULL,

    CONSTRAINT PK_DeliveryOrder PRIMARY KEY (Id),
    CONSTRAINT CK_DeliveryOrder_TimeSlot CHECK (TimeSlotEnd IS NULL OR TimeSlotStart IS NULL OR TimeSlotEnd > TimeSlotStart),
    CONSTRAINT FK_DeliveryOrder_SalesOrderId FOREIGN KEY (SalesOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_DeliveryOrder_PickListId FOREIGN KEY (PickListId) REFERENCES dbo.PickList(Id),
    CONSTRAINT FK_DeliveryOrder_CustomerDeliveryAddressId FOREIGN KEY (CustomerDeliveryAddressId) REFERENCES dbo.CustomerDeliveryAddress(Id),
    CONSTRAINT FK_DeliveryOrder_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_DeliveryOrder_PackedById FOREIGN KEY (PackedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DeliveryOrder_CarrierId FOREIGN KEY (CarrierId) REFERENCES dbo.Carrier(Id),
    CONSTRAINT FK_DeliveryOrder_VehicleId FOREIGN KEY (VehicleId) REFERENCES dbo.Vehicle(Id),
    CONSTRAINT FK_DeliveryOrder_DriverId FOREIGN KEY (DriverId) REFERENCES dbo.Driver(Id),
    CONSTRAINT FK_DeliveryOrder_DeliveryCostCurrencyId FOREIGN KEY (DeliveryCostCurrencyId) REFERENCES dbo.Currency(Id),
    CONSTRAINT FK_DeliveryOrder_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_DeliveryOrder_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_DeliveryOrder_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DeliveryOrder_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DeliveryOrder_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Delivery_Number
    ON dbo.DeliveryOrder (DeliveryNumber);

CREATE UNIQUE INDEX UX_Delivery_Order
    ON dbo.DeliveryOrder (SalesOrderId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_PickList ON dbo.DeliveryOrder (PickListId) WHERE PickListId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_CustomerDeliveryAddress ON dbo.DeliveryOrder (CustomerDeliveryAddressId);
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_Factory ON dbo.DeliveryOrder (FactoryId);
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_PackedBy ON dbo.DeliveryOrder (PackedById) WHERE PackedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_Carrier ON dbo.DeliveryOrder (CarrierId) WHERE CarrierId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_Vehicle ON dbo.DeliveryOrder (VehicleId) WHERE VehicleId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_Driver ON dbo.DeliveryOrder (DriverId) WHERE DriverId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_StatusDocumentTypeId_StatusId ON dbo.DeliveryOrder (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_ScheduledDate ON dbo.DeliveryOrder (ScheduledDate);
CREATE NONCLUSTERED INDEX IX_DeliveryOrder_DeliveryCostCurrency ON dbo.DeliveryOrder (DeliveryCostCurrencyId) WHERE DeliveryCostCurrencyId IS NOT NULL;
GO
