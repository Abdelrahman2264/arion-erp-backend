SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.CostCenter (
    Id           BIGINT        NOT NULL IDENTITY(1,1),
    Code         NVARCHAR(20)  NOT NULL,
    Name         NVARCHAR(100) NOT NULL,
    FactoryId    BIGINT        NOT NULL,
    DepartmentId BIGINT        NULL,
    IsActive     BIT           NOT NULL CONSTRAINT DF_CostCenter_IsActive DEFAULT 1,
    IsSimulated  BIT           NOT NULL CONSTRAINT DF_CostCenter_IsSimulated DEFAULT 0,
    IsDeleted    BIT           NOT NULL CONSTRAINT DF_CostCenter_IsDeleted DEFAULT 0,
    CreatedAt    DATETIME2(3)  NOT NULL CONSTRAINT DF_CostCenter_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById  BIGINT        NOT NULL,
    UpdatedAt    DATETIME2(3)  NULL,
    UpdatedById  BIGINT        NULL,
    RowVersion   ROWVERSION    NOT NULL,
    DeletedAt    DATETIME2(3)  NULL,
    DeletedById  BIGINT        NULL,

    CONSTRAINT PK_CostCenter PRIMARY KEY (Id),
    CONSTRAINT FK_CostCenter_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_CostCenter_DepartmentId FOREIGN KEY (DepartmentId) REFERENCES dbo.Department(Id),
    CONSTRAINT FK_CostCenter_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CostCenter_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_CostCenter_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_CostCenter_Code
    ON dbo.CostCenter (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_CostCenter_Factory ON dbo.CostCenter (FactoryId);
CREATE NONCLUSTERED INDEX IX_CostCenter_Department ON dbo.CostCenter (DepartmentId) WHERE DepartmentId IS NOT NULL;
GO
