SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ModelLeadTime (
    Id                BIGINT       NOT NULL IDENTITY(1,1),
    ProductModelId    BIGINT       NOT NULL,
    FactoryId         BIGINT       NULL,  -- NULL means all factories
    StandardDays      DECIMAL(9,2) NOT NULL,
    ActualAverageDays DECIMAL(9,2) NULL,  -- Updated from completed production orders
    IsActive          BIT          NOT NULL CONSTRAINT DF_ModelLeadTime_IsActive DEFAULT 1,
    IsSimulated       BIT          NOT NULL CONSTRAINT DF_ModelLeadTime_IsSimulated DEFAULT 0,
    IsDeleted         BIT          NOT NULL CONSTRAINT DF_ModelLeadTime_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3) NOT NULL CONSTRAINT DF_ModelLeadTime_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT       NOT NULL,
    UpdatedAt         DATETIME2(3) NULL,
    UpdatedById       BIGINT       NULL,
    RowVersion        ROWVERSION   NOT NULL,
    DeletedAt         DATETIME2(3) NULL,
    DeletedById       BIGINT       NULL,

    CONSTRAINT PK_ModelLeadTime PRIMARY KEY (Id),
    CONSTRAINT FK_ModelLeadTime_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_ModelLeadTime_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_ModelLeadTime_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ModelLeadTime_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ModelLeadTime_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ModelLeadTime
    ON dbo.ModelLeadTime (ProductModelId, FactoryId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ModelLeadTime_Factory ON dbo.ModelLeadTime (FactoryId) WHERE FactoryId IS NOT NULL;
GO
