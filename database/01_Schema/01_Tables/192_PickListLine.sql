SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PickListLine (
    Id                BIGINT       NOT NULL IDENTITY(1,1),
    PickListId        BIGINT       NOT NULL,
    UnitId            BIGINT       NOT NULL,
    StorageLocationId BIGINT       NULL,
    PickedAt          DATETIME2(3) NULL,
    IsDeleted         BIT          NOT NULL CONSTRAINT DF_PickListLine_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3) NOT NULL CONSTRAINT DF_PickListLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT       NOT NULL,
    UpdatedAt         DATETIME2(3) NULL,
    UpdatedById       BIGINT       NULL,
    RowVersion        ROWVERSION   NOT NULL,
    DeletedAt         DATETIME2(3) NULL,
    DeletedById       BIGINT       NULL,

    CONSTRAINT PK_PickListLine PRIMARY KEY (Id),
    CONSTRAINT FK_PickListLine_PickListId FOREIGN KEY (PickListId) REFERENCES dbo.PickList(Id),
    CONSTRAINT FK_PickListLine_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_PickListLine_StorageLocationId FOREIGN KEY (StorageLocationId) REFERENCES dbo.StorageLocation(Id),
    CONSTRAINT FK_PickListLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PickListLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PickListLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PickListLine
    ON dbo.PickListLine (PickListId, UnitId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PickListLine_Unit ON dbo.PickListLine (UnitId);
CREATE NONCLUSTERED INDEX IX_PickListLine_StorageLocation ON dbo.PickListLine (StorageLocationId) WHERE StorageLocationId IS NOT NULL;
GO
