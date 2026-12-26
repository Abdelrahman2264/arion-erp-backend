SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.AllocationRule (
    Id            BIGINT        NOT NULL IDENTITY(1,1),
    Code          NVARCHAR(40)  NOT NULL,
    Name          NVARCHAR(150) NOT NULL,
    CostType      NVARCHAR(14)  NOT NULL,
    FactoryId     BIGINT        NULL,
    DepartmentId  BIGINT        NULL,
    EffectiveFrom DATE          NOT NULL,
    EffectiveTo   DATE          NULL,
    IsActive      BIT           NOT NULL CONSTRAINT DF_AllocationRule_IsActive DEFAULT 1,
    IsDeleted     BIT           NOT NULL CONSTRAINT DF_AllocationRule_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3)  NOT NULL CONSTRAINT DF_AllocationRule_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT        NOT NULL,
    UpdatedAt     DATETIME2(3)  NULL,
    UpdatedById   BIGINT        NULL,
    RowVersion    ROWVERSION    NOT NULL,
    DeletedAt     DATETIME2(3)  NULL,
    DeletedById   BIGINT        NULL,

    CONSTRAINT PK_AllocationRule PRIMARY KEY (Id),
    CONSTRAINT CK_AllocationRule_CostType CHECK (CostType IN ('Material','LabourOverhead','Delivery','Warranty','Scrap','Salary')),
    CONSTRAINT CK_AllocationRule_EffectiveTo CHECK (EffectiveTo IS NULL OR EffectiveTo >= EffectiveFrom),
    CONSTRAINT FK_AllocationRule_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_AllocationRule_DepartmentId FOREIGN KEY (DepartmentId) REFERENCES dbo.Department(Id),
    CONSTRAINT FK_AllocationRule_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AllocationRule_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AllocationRule_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AllocationRule
    ON dbo.AllocationRule (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_AllocationRule_Factory ON dbo.AllocationRule (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AllocationRule_Department ON dbo.AllocationRule (DepartmentId) WHERE DepartmentId IS NOT NULL;
GO
