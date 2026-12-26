SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SupplierDelayRecord (
    Id                         BIGINT        NOT NULL IDENTITY(1,1),
    PoShipmentId               BIGINT        NOT NULL,
    PreviousExpectedDate       DATE          NOT NULL,
    NewExpectedDate            DATE          NOT NULL,
    ReasonId                   BIGINT        NULL,
    Notes                      NVARCHAR(500) NULL,
    RecordedAt                 DATETIME2(3)  NOT NULL,
    PlanningNotifiedAt         DATETIME2(3)  NULL,
    AlternativePurchaseOrderId BIGINT        NULL,
    IsDeleted                  BIT           NOT NULL CONSTRAINT DF_SupplierDelayRecord_IsDeleted DEFAULT 0,
    CreatedAt                  DATETIME2(3)  NOT NULL CONSTRAINT DF_SupplierDelayRecord_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                BIGINT        NOT NULL,
    UpdatedAt                  DATETIME2(3)  NULL,
    UpdatedById                BIGINT        NULL,
    RowVersion                 ROWVERSION    NOT NULL,
    DeletedAt                  DATETIME2(3)  NULL,
    DeletedById                BIGINT        NULL,

    CONSTRAINT PK_SupplierDelayRecord PRIMARY KEY (Id),
    CONSTRAINT FK_SupplierDelayRecord_PoShipmentId FOREIGN KEY (PoShipmentId) REFERENCES dbo.PoShipment(Id),
    CONSTRAINT FK_SupplierDelayRecord_ReasonId FOREIGN KEY (ReasonId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_SupplierDelayRecord_AlternativePurchaseOrderId FOREIGN KEY (AlternativePurchaseOrderId) REFERENCES dbo.PurchaseOrder(Id),
    CONSTRAINT FK_SupplierDelayRecord_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierDelayRecord_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SupplierDelayRecord_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SupplierDelayRecord_PoShipment ON dbo.SupplierDelayRecord (PoShipmentId);
CREATE NONCLUSTERED INDEX IX_SupplierDelayRecord_AlternativePurchaseOrder ON dbo.SupplierDelayRecord (AlternativePurchaseOrderId) WHERE AlternativePurchaseOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_SupplierDelayRecord_Reason ON dbo.SupplierDelayRecord (ReasonId) WHERE ReasonId IS NOT NULL;
GO
