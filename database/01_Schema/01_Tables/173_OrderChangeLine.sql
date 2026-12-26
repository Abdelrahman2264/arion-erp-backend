SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.OrderChangeLine (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    OrderChangeRequestId BIGINT        NOT NULL,
    SalesOrderLineId     BIGINT        NOT NULL,
    OldQuantity          DECIMAL(18,3) NULL,
    NewQuantity          DECIMAL(18,3) NULL,
    OldDate              DATE          NULL,
    NewDate              DATE          NULL,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_OrderChangeLine_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_OrderChangeLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_OrderChangeLine PRIMARY KEY (Id),
    CONSTRAINT FK_OrderChangeLine_OrderChangeRequestId FOREIGN KEY (OrderChangeRequestId) REFERENCES dbo.OrderChangeRequest(Id),
    CONSTRAINT FK_OrderChangeLine_SalesOrderLineId FOREIGN KEY (SalesOrderLineId) REFERENCES dbo.SalesOrderLine(Id),
    CONSTRAINT FK_OrderChangeLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_OrderChangeLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_OrderChangeLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_OrderChangeLine_OrderChangeRequest ON dbo.OrderChangeLine (OrderChangeRequestId);
CREATE NONCLUSTERED INDEX IX_OrderChangeLine_SalesOrderLine ON dbo.OrderChangeLine (SalesOrderLineId);
GO
