SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.DeliveryLine (
    Id               BIGINT       NOT NULL IDENTITY(1,1),
    DeliveryOrderId  BIGINT       NOT NULL,
    SalesOrderLineId BIGINT       NOT NULL,
    UnitId           BIGINT       NOT NULL,
    IsDeleted        BIT          NOT NULL CONSTRAINT DF_DeliveryLine_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3) NOT NULL CONSTRAINT DF_DeliveryLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT       NOT NULL,
    UpdatedAt        DATETIME2(3) NULL,
    UpdatedById      BIGINT       NULL,
    RowVersion       ROWVERSION   NOT NULL,
    DeletedAt        DATETIME2(3) NULL,
    DeletedById      BIGINT       NULL,

    CONSTRAINT PK_DeliveryLine PRIMARY KEY (Id),
    CONSTRAINT FK_DeliveryLine_DeliveryOrderId FOREIGN KEY (DeliveryOrderId) REFERENCES dbo.DeliveryOrder(Id),
    CONSTRAINT FK_DeliveryLine_SalesOrderLineId FOREIGN KEY (SalesOrderLineId) REFERENCES dbo.SalesOrderLine(Id),
    CONSTRAINT FK_DeliveryLine_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_DeliveryLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DeliveryLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DeliveryLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_DeliveryLine
    ON dbo.DeliveryLine (DeliveryOrderId, UnitId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DeliveryLine_SalesOrderLine ON dbo.DeliveryLine (SalesOrderLineId);
CREATE NONCLUSTERED INDEX IX_DeliveryLine_Unit ON dbo.DeliveryLine (UnitId);
GO
