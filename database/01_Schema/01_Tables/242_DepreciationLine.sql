SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.DepreciationLine (
    Id                     BIGINT        NOT NULL IDENTITY(1,1),
    DepreciationRunId      BIGINT        NOT NULL,
    FixedAssetId           BIGINT        NOT NULL,
    CostCenterId           BIGINT        NOT NULL,
    DepreciationAmountBase DECIMAL(18,2) NOT NULL,
    AccumulatedAfterBase   DECIMAL(18,2) NOT NULL,
    NetBookValueAfterBase  DECIMAL(18,2) NOT NULL,
    IsDeleted              BIT           NOT NULL CONSTRAINT DF_DepreciationLine_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3)  NOT NULL CONSTRAINT DF_DepreciationLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT        NOT NULL,
    UpdatedAt              DATETIME2(3)  NULL,
    UpdatedById            BIGINT        NULL,
    RowVersion             ROWVERSION    NOT NULL,
    DeletedAt              DATETIME2(3)  NULL,
    DeletedById            BIGINT        NULL,

    CONSTRAINT PK_DepreciationLine PRIMARY KEY (Id),
    CONSTRAINT FK_DepreciationLine_DepreciationRunId FOREIGN KEY (DepreciationRunId) REFERENCES dbo.DepreciationRun(Id),
    CONSTRAINT FK_DepreciationLine_FixedAssetId FOREIGN KEY (FixedAssetId) REFERENCES dbo.FixedAsset(Id),
    CONSTRAINT FK_DepreciationLine_CostCenterId FOREIGN KEY (CostCenterId) REFERENCES dbo.CostCenter(Id),
    CONSTRAINT FK_DepreciationLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DepreciationLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DepreciationLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_DepreciationLine
    ON dbo.DepreciationLine (DepreciationRunId, FixedAssetId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DepreciationLine_FixedAsset ON dbo.DepreciationLine (FixedAssetId);
CREATE NONCLUSTERED INDEX IX_DepreciationLine_CostCenter ON dbo.DepreciationLine (CostCenterId);
GO
