SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StockStatus (
    Id                     BIGINT       NOT NULL IDENTITY(1,1),
    Code                   NVARCHAR(20) NOT NULL,
    Name                   NVARCHAR(60) NOT NULL,
    SortOrder              INT          NOT NULL,
    IsAvailableForPlanning BIT          NOT NULL,
    IsPhysicalStock        BIT          NOT NULL,
    IsActive               BIT          NOT NULL CONSTRAINT DF_StockStatus_IsActive DEFAULT 1,
    IsDeleted              BIT          NOT NULL CONSTRAINT DF_StockStatus_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3) NOT NULL CONSTRAINT DF_StockStatus_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT       NOT NULL,
    UpdatedAt              DATETIME2(3) NULL,
    UpdatedById            BIGINT       NULL,
    RowVersion             ROWVERSION   NOT NULL,
    DeletedAt              DATETIME2(3) NULL,
    DeletedById            BIGINT       NULL,

    CONSTRAINT PK_StockStatus PRIMARY KEY (Id),
    CONSTRAINT FK_StockStatus_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockStatus_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StockStatus_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StockStatus_Code
    ON dbo.StockStatus (Code)
    WHERE IsDeleted = 0;
GO
