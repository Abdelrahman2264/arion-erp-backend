SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- One current record per unit; IsActive becomes 0 once the unit is returned or replaced
CREATE TABLE dbo.InstalledEquipment (
    Id                           BIGINT       NOT NULL IDENTITY(1,1),
    UnitId                       BIGINT       NOT NULL,
    CustomerCompanyId            BIGINT       NOT NULL,
    DeliveryOrderId              BIGINT       NOT NULL,
    SalesOrderLineId             BIGINT       NOT NULL,
    WarrantyStartDate            DATE         NOT NULL,  -- Confirmed delivery date
    WarrantyEndDate              DATE         NOT NULL,  -- Start plus the model's warranty; a replacement keeps the original end date
    ReplacesInstalledEquipmentId BIGINT       NULL,      -- Previous record when a replacement inherits the warranty
    EndedAt                      DATETIME2(3) NULL,
    EndReasonId                  BIGINT       NULL,      -- Returned, Replaced, Void
    IsActive                     BIT          NOT NULL CONSTRAINT DF_InstalledEquipment_IsActive DEFAULT 1,
    IsSimulated                  BIT          NOT NULL CONSTRAINT DF_InstalledEquipment_IsSimulated DEFAULT 0,
    IsDeleted                    BIT          NOT NULL CONSTRAINT DF_InstalledEquipment_IsDeleted DEFAULT 0,
    CreatedAt                    DATETIME2(3) NOT NULL CONSTRAINT DF_InstalledEquipment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                  BIGINT       NOT NULL,
    UpdatedAt                    DATETIME2(3) NULL,
    UpdatedById                  BIGINT       NULL,
    RowVersion                   ROWVERSION   NOT NULL,
    DeletedAt                    DATETIME2(3) NULL,
    DeletedById                  BIGINT       NULL,

    CONSTRAINT PK_InstalledEquipment PRIMARY KEY (Id),
    CONSTRAINT CK_InstalledEquipment_Warranty CHECK (WarrantyEndDate >= WarrantyStartDate),
    CONSTRAINT FK_InstalledEquipment_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_InstalledEquipment_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_InstalledEquipment_DeliveryOrderId FOREIGN KEY (DeliveryOrderId) REFERENCES dbo.DeliveryOrder(Id),
    CONSTRAINT FK_InstalledEquipment_SalesOrderLineId FOREIGN KEY (SalesOrderLineId) REFERENCES dbo.SalesOrderLine(Id),
    CONSTRAINT FK_InstalledEquipment_ReplacesInstalledEquipmentId FOREIGN KEY (ReplacesInstalledEquipmentId) REFERENCES dbo.InstalledEquipment(Id),
    CONSTRAINT FK_InstalledEquipment_EndReasonId FOREIGN KEY (EndReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_InstalledEquipment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_InstalledEquipment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_InstalledEquipment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Installed_Current
    ON dbo.InstalledEquipment (UnitId)
    WHERE IsActive = 1 AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_InstalledEquipment_Unit ON dbo.InstalledEquipment (UnitId);
CREATE NONCLUSTERED INDEX IX_InstalledEquipment_CustomerCompany ON dbo.InstalledEquipment (CustomerCompanyId);
CREATE NONCLUSTERED INDEX IX_InstalledEquipment_DeliveryOrder ON dbo.InstalledEquipment (DeliveryOrderId);
CREATE NONCLUSTERED INDEX IX_InstalledEquipment_SalesOrderLine ON dbo.InstalledEquipment (SalesOrderLineId);
CREATE NONCLUSTERED INDEX IX_InstalledEquipment_ReplacesInstalledEquipment ON dbo.InstalledEquipment (ReplacesInstalledEquipmentId) WHERE ReplacesInstalledEquipmentId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_InstalledEquipment_WarrantyEndDate ON dbo.InstalledEquipment (WarrantyEndDate);
CREATE NONCLUSTERED INDEX IX_InstalledEquipment_EndReason ON dbo.InstalledEquipment (EndReasonId) WHERE EndReasonId IS NOT NULL;
GO
