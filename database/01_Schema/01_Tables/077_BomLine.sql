SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.BomLine (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    BomId           BIGINT        NOT NULL,
    ComponentItemId BIGINT        NOT NULL,
    QuantityPerUnit DECIMAL(18,4) NOT NULL,
    UnitOfMeasureId BIGINT        NOT NULL,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_BomLine_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_BomLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_BomLine PRIMARY KEY (Id),
    CONSTRAINT FK_BomLine_BomId FOREIGN KEY (BomId) REFERENCES dbo.Bom(Id),
    CONSTRAINT FK_BomLine_ComponentItemId FOREIGN KEY (ComponentItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_BomLine_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_BomLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BomLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BomLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_BomLine_BomId_ComponentItemId
    ON dbo.BomLine (BomId, ComponentItemId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_BomLine_ComponentItem ON dbo.BomLine (ComponentItemId);
CREATE NONCLUSTERED INDEX IX_BomLine_UnitOfMeasure ON dbo.BomLine (UnitOfMeasureId);
GO
