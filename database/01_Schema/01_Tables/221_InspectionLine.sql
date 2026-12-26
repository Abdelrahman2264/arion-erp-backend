SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.InspectionLine (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    InspectionId      BIGINT        NOT NULL,
    UnitId            BIGINT        NULL,  -- Unit lines
    StockBatchId      BIGINT        NULL,  -- Lot lines
    InspectedQuantity DECIMAL(18,3) NOT NULL,
    AcceptedQuantity  DECIMAL(18,3) NOT NULL,
    RejectedQuantity  DECIMAL(18,3) NOT NULL,
    Result            NVARCHAR(4)   NOT NULL,
    Notes             NVARCHAR(500) NULL,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_InspectionLine_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_InspectionLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_InspectionLine PRIMARY KEY (Id),
    CONSTRAINT CK_InspectionLine CHECK (
        ((UnitId IS NOT NULL AND StockBatchId IS NULL) OR (UnitId IS NULL AND StockBatchId IS NOT NULL))
        AND AcceptedQuantity + RejectedQuantity = InspectedQuantity
        AND Result IN ('Pass','Fail')),
    CONSTRAINT FK_InspectionLine_InspectionId FOREIGN KEY (InspectionId) REFERENCES dbo.Inspection(Id),
    CONSTRAINT FK_InspectionLine_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_InspectionLine_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_InspectionLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_InspectionLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_InspectionLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_InspectionLine_Inspection ON dbo.InspectionLine (InspectionId);
CREATE NONCLUSTERED INDEX IX_InspectionLine_Unit ON dbo.InspectionLine (UnitId) WHERE UnitId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_InspectionLine_StockBatch ON dbo.InspectionLine (StockBatchId) WHERE StockBatchId IS NOT NULL;
GO
