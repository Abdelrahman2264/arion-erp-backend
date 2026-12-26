SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Region (
    Id             BIGINT        NOT NULL IDENTITY(1,1),
    ParentRegionId BIGINT        NULL,
    Code           NVARCHAR(20)  NOT NULL,
    Name           NVARCHAR(100) NOT NULL,
    RegionType     NVARCHAR(15)  NOT NULL,
    IsActive       BIT           NOT NULL CONSTRAINT DF_Region_IsActive DEFAULT 1,
    IsDeleted      BIT           NOT NULL CONSTRAINT DF_Region_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3)  NOT NULL CONSTRAINT DF_Region_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT        NOT NULL,
    UpdatedAt      DATETIME2(3)  NULL,
    UpdatedById    BIGINT        NULL,
    RowVersion     ROWVERSION    NOT NULL,
    DeletedAt      DATETIME2(3)  NULL,
    DeletedById    BIGINT        NULL,

    CONSTRAINT PK_Region PRIMARY KEY (Id),
    CONSTRAINT CK_Region_RegionType CHECK (RegionType IN ('Country','Governorate','City')),
    CONSTRAINT FK_Region_ParentRegionId FOREIGN KEY (ParentRegionId) REFERENCES dbo.Region(Id),
    CONSTRAINT FK_Region_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Region_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Region_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Region_Code
    ON dbo.Region (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Region_ParentRegion ON dbo.Region (ParentRegionId);
GO
