SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: the unit must be on a delivered, not-yet-returned delivery of the return's sales order
CREATE TABLE dbo.CustomerReturnLine (
    Id                     BIGINT       NOT NULL IDENTITY(1,1),
    CustomerReturnId       BIGINT       NOT NULL,
    SalesOrderLineId       BIGINT       NOT NULL,
    DeliveryLineId         BIGINT       NOT NULL,  -- Delivery the unit left on
    UnitId                 BIGINT       NOT NULL,
    NonConformanceReportId BIGINT       NULL,
    DispositionId          BIGINT       NULL,      -- Restock, Rework, Scrap
    IsDeleted              BIT          NOT NULL CONSTRAINT DF_CustomerReturnLine_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerReturnLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT       NOT NULL,
    UpdatedAt              DATETIME2(3) NULL,
    UpdatedById            BIGINT       NULL,
    RowVersion             ROWVERSION   NOT NULL,
    DeletedAt              DATETIME2(3) NULL,
    DeletedById            BIGINT       NULL,

    CONSTRAINT PK_CustomerReturnLine PRIMARY KEY (Id),
    CONSTRAINT FK_CustomerReturnLine_CustomerReturnId FOREIGN KEY (CustomerReturnId) REFERENCES dbo.CustomerReturn(Id),
    CONSTRAINT FK_CustomerReturnLine_SalesOrderLineId FOREIGN KEY (SalesOrderLineId) REFERENCES dbo.SalesOrderLine(Id),
    CONSTRAINT FK_CustomerReturnLine_DeliveryLineId FOREIGN KEY (DeliveryLineId) REFERENCES dbo.DeliveryLine(Id),
    CONSTRAINT FK_CustomerReturnLine_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_CustomerReturnLine_NonConformanceReportId FOREIGN KEY (NonConformanceReportId) REFERENCES dbo.NonConformanceReport(Id),
    CONSTRAINT FK_CustomerReturnLine_DispositionId FOREIGN KEY (DispositionId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_CustomerReturnLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerReturnLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CustomerReturnLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_CustomerReturnLine
    ON dbo.CustomerReturnLine (CustomerReturnId, UnitId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_CustomerReturnLine_SalesOrderLine ON dbo.CustomerReturnLine (SalesOrderLineId);
CREATE NONCLUSTERED INDEX IX_CustomerReturnLine_DeliveryLine ON dbo.CustomerReturnLine (DeliveryLineId);
CREATE NONCLUSTERED INDEX IX_CustomerReturnLine_Unit ON dbo.CustomerReturnLine (UnitId);
CREATE NONCLUSTERED INDEX IX_CustomerReturnLine_NonConformanceReport ON dbo.CustomerReturnLine (NonConformanceReportId) WHERE NonConformanceReportId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_CustomerReturnLine_Disposition ON dbo.CustomerReturnLine (DispositionId) WHERE DispositionId IS NOT NULL;
GO
