SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ForecastValue (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    ForecastRunId     BIGINT        NOT NULL,
    ProductLineId     BIGINT        NOT NULL,
    FactoryId         BIGINT        NOT NULL,
    PeriodStart       DATE          NOT NULL,
    PeriodEnd         DATE          NOT NULL,
    PredictedQuantity DECIMAL(18,3) NOT NULL,
    LowerBound        DECIMAL(18,3) NOT NULL,
    UpperBound        DECIMAL(18,3) NOT NULL,
    IsDeleted         BIT           NOT NULL CONSTRAINT DF_ForecastValue_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_ForecastValue_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,
    UpdatedAt         DATETIME2(3)  NULL,
    UpdatedById       BIGINT        NULL,
    RowVersion        ROWVERSION    NOT NULL,
    DeletedAt         DATETIME2(3)  NULL,
    DeletedById       BIGINT        NULL,

    CONSTRAINT PK_ForecastValue PRIMARY KEY (Id),
    CONSTRAINT CK_ForecastValue_Bounds CHECK (LowerBound <= PredictedQuantity AND PredictedQuantity <= UpperBound),
    CONSTRAINT CK_ForecastValue_PeriodEnd CHECK (PeriodEnd >= PeriodStart),
    CONSTRAINT FK_ForecastValue_ForecastRunId FOREIGN KEY (ForecastRunId) REFERENCES dbo.ForecastRun(Id),
    CONSTRAINT FK_ForecastValue_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_ForecastValue_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_ForecastValue_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastValue_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastValue_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ForecastValue
    ON dbo.ForecastValue (ForecastRunId, ProductLineId, FactoryId, PeriodStart)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ForecastValue_ProductLine ON dbo.ForecastValue (ProductLineId);
CREATE NONCLUSTERED INDEX IX_ForecastValue_Factory ON dbo.ForecastValue (FactoryId);
GO
