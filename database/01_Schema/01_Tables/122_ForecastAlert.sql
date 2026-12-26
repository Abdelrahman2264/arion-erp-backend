SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ForecastAlert (
    Id               BIGINT        NOT NULL IDENTITY(1,1),
    ForecastValueId  BIGINT        NOT NULL,
    ProductLineId    BIGINT        NOT NULL,
    FactoryId        BIGINT        NOT NULL,
    PeriodStart      DATE          NOT NULL,
    ForecastQuantity DECIMAL(18,3) NOT NULL,
    ActualQuantity   DECIMAL(18,3) NOT NULL,
    DeviationPercent DECIMAL(9,4)  NOT NULL,
    ThresholdPercent DECIMAL(9,4)  NOT NULL,
    RaisedAt         DATETIME2(3)  NOT NULL,
    AcknowledgedAt   DATETIME2(3)  NULL,
    AcknowledgedById BIGINT        NULL,
    IsDeleted        BIT           NOT NULL CONSTRAINT DF_ForecastAlert_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_ForecastAlert_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT        NOT NULL,
    UpdatedAt        DATETIME2(3)  NULL,
    UpdatedById      BIGINT        NULL,
    RowVersion       ROWVERSION    NOT NULL,
    DeletedAt        DATETIME2(3)  NULL,
    DeletedById      BIGINT        NULL,

    CONSTRAINT PK_ForecastAlert PRIMARY KEY (Id),
    CONSTRAINT FK_ForecastAlert_ForecastValueId FOREIGN KEY (ForecastValueId) REFERENCES dbo.ForecastValue(Id),
    CONSTRAINT FK_ForecastAlert_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_ForecastAlert_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_ForecastAlert_AcknowledgedById FOREIGN KEY (AcknowledgedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastAlert_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastAlert_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastAlert_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_ForecastAlert
    ON dbo.ForecastAlert (ProductLineId, FactoryId, PeriodStart);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ForecastAlert_ForecastValue ON dbo.ForecastAlert (ForecastValueId);
CREATE NONCLUSTERED INDEX IX_ForecastAlert_Factory ON dbo.ForecastAlert (FactoryId);
CREATE NONCLUSTERED INDEX IX_ForecastAlert_AcknowledgedBy ON dbo.ForecastAlert (AcknowledgedById) WHERE AcknowledgedById IS NOT NULL;
GO
