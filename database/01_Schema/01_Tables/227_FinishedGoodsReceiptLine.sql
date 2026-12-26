SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.FinishedGoodsReceiptLine (
    Id                     BIGINT       NOT NULL IDENTITY(1,1),
    FinishedGoodsReceiptId BIGINT       NOT NULL,
    UnitId                 BIGINT       NOT NULL,  -- One receipt line per unit
    StorageLocationId      BIGINT       NULL,
    IsDeleted              BIT          NOT NULL CONSTRAINT DF_FinishedGoodsReceiptLine_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3) NOT NULL CONSTRAINT DF_FinishedGoodsReceiptLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT       NOT NULL,
    UpdatedAt              DATETIME2(3) NULL,
    UpdatedById            BIGINT       NULL,
    RowVersion             ROWVERSION   NOT NULL,
    DeletedAt              DATETIME2(3) NULL,
    DeletedById            BIGINT       NULL,

    CONSTRAINT PK_FinishedGoodsReceiptLine PRIMARY KEY (Id),
    CONSTRAINT FK_FinishedGoodsReceiptLine_FinishedGoodsReceiptId FOREIGN KEY (FinishedGoodsReceiptId) REFERENCES dbo.FinishedGoodsReceipt(Id),
    CONSTRAINT FK_FinishedGoodsReceiptLine_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_FinishedGoodsReceiptLine_StorageLocationId FOREIGN KEY (StorageLocationId) REFERENCES dbo.StorageLocation(Id),
    CONSTRAINT FK_FinishedGoodsReceiptLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FinishedGoodsReceiptLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_FinishedGoodsReceiptLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_FGReceiptLine_Unit
    ON dbo.FinishedGoodsReceiptLine (UnitId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_FinishedGoodsReceiptLine_FinishedGoodsReceipt ON dbo.FinishedGoodsReceiptLine (FinishedGoodsReceiptId);
CREATE NONCLUSTERED INDEX IX_FinishedGoodsReceiptLine_StorageLocation ON dbo.FinishedGoodsReceiptLine (StorageLocationId) WHERE StorageLocationId IS NOT NULL;
GO
