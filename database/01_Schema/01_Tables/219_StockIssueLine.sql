SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StockIssueLine (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    StockIssueId    BIGINT        NOT NULL,
    ItemId          BIGINT        NOT NULL,
    StockBatchId    BIGINT        NULL,
    UnitId          BIGINT        NULL,      -- Serialized finished goods
    Quantity        DECIMAL(18,3) NOT NULL,
    UnitOfMeasureId BIGINT        NOT NULL,
    UnitCostBase    DECIMAL(18,4) NOT NULL,  -- FIFO cost consumed
    ReservationId   BIGINT        NULL,
    StockMovementId BIGINT        NULL,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_StockIssueLine_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_StockIssueLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_StockIssueLine PRIMARY KEY (Id),
    CONSTRAINT CK_StockIssueLine CHECK (Quantity > 0),  -- Serialized items use Quantity = 1 with UnitId set
    CONSTRAINT FK_StockIssueLine_StockIssueId FOREIGN KEY (StockIssueId) REFERENCES dbo.StockIssue(Id),
    CONSTRAINT FK_StockIssueLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_StockIssueLine_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_StockIssueLine_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_StockIssueLine_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_StockIssueLine_ReservationId FOREIGN KEY (ReservationId) REFERENCES dbo.Reservation(Id),
    CONSTRAINT FK_StockIssueLine_StockMovementId FOREIGN KEY (StockMovementId) REFERENCES dbo.StockMovement(Id),
    CONSTRAINT FK_StockIssueLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockIssueLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockIssueLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StockIssueLine_StockIssue ON dbo.StockIssueLine (StockIssueId);
CREATE NONCLUSTERED INDEX IX_StockIssueLine_Item ON dbo.StockIssueLine (ItemId);
CREATE NONCLUSTERED INDEX IX_StockIssueLine_StockBatch ON dbo.StockIssueLine (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockIssueLine_Unit ON dbo.StockIssueLine (UnitId) WHERE UnitId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockIssueLine_Reservation ON dbo.StockIssueLine (ReservationId) WHERE ReservationId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockIssueLine_StockMovement ON dbo.StockIssueLine (StockMovementId) WHERE StockMovementId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StockIssueLine_UnitOfMeasure ON dbo.StockIssueLine (UnitOfMeasureId);
GO
