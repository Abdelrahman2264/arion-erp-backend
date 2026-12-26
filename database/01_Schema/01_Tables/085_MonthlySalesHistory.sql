SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.MonthlySalesHistory (
    Id            BIGINT        NOT NULL IDENTITY(1,1),
    ProductLineId BIGINT        NOT NULL,
    FactoryId     BIGINT        NOT NULL,  -- Production factory; owning factory for unplanned orders
    MonthStart    DATE          NOT NULL,
    QuantitySold  INT           NOT NULL,
    RevenueBase   DECIMAL(18,2) NOT NULL,
    OrderCount    INT           NOT NULL,
    HadPromotion  BIT           NOT NULL,
    Source        NVARCHAR(10)  NOT NULL,
    AggregatedAt  DATETIME2(3)  NULL,
    IsDeleted     BIT           NOT NULL CONSTRAINT DF_MonthlySalesHistory_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3)  NOT NULL CONSTRAINT DF_MonthlySalesHistory_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT        NOT NULL,
    UpdatedAt     DATETIME2(3)  NULL,
    UpdatedById   BIGINT        NULL,
    RowVersion    ROWVERSION    NOT NULL,
    DeletedAt     DATETIME2(3)  NULL,
    DeletedById   BIGINT        NULL,

    CONSTRAINT PK_MonthlySalesHistory PRIMARY KEY (Id),
    CONSTRAINT CK_MonthlySalesHistory_QuantitySold CHECK (QuantitySold >= 0),
    CONSTRAINT CK_MonthlySalesHistory_Source CHECK (Source IN ('Aggregated','Simulated')),
    CONSTRAINT FK_MonthlySalesHistory_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_MonthlySalesHistory_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_MonthlySalesHistory_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_MonthlySalesHistory_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_MonthlySalesHistory_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_MonthlySalesHistory
    ON dbo.MonthlySalesHistory (ProductLineId, FactoryId, MonthStart)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_MonthlySalesHistory_Factory ON dbo.MonthlySalesHistory (FactoryId);
GO
