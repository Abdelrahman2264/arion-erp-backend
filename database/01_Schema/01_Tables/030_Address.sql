SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Address (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    Line1       NVARCHAR(200) NOT NULL,
    Line2       NVARCHAR(200) NULL,
    RegionId    BIGINT        NULL,
    PostalCode  NVARCHAR(20)  NULL,
    Notes       NVARCHAR(300) NULL,
    IsSimulated BIT           NOT NULL CONSTRAINT DF_Address_IsSimulated DEFAULT 0,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_Address_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_Address_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_Address PRIMARY KEY (Id),
    CONSTRAINT FK_Address_RegionId FOREIGN KEY (RegionId) REFERENCES dbo.Region(Id),
    CONSTRAINT FK_Address_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Address_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Address_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Address_Region ON dbo.Address (RegionId) WHERE RegionId IS NOT NULL;
GO
