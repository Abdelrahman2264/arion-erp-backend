SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SparePartRequestLine (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    SparePartRequestId BIGINT        NOT NULL,
    ItemId             BIGINT        NOT NULL,
    Quantity           DECIMAL(18,3) NOT NULL,
    UnitOfMeasureId    BIGINT        NOT NULL,
    IssuedQuantity     DECIMAL(18,3) NOT NULL,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_SparePartRequestLine_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_SparePartRequestLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_SparePartRequestLine PRIMARY KEY (Id),
    CONSTRAINT CK_SparePartRequestLine CHECK (Quantity > 0 AND IssuedQuantity <= Quantity),
    CONSTRAINT FK_SparePartRequestLine_SparePartRequestId FOREIGN KEY (SparePartRequestId) REFERENCES dbo.SparePartRequest(Id),
    CONSTRAINT FK_SparePartRequestLine_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_SparePartRequestLine_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_SparePartRequestLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SparePartRequestLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SparePartRequestLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SparePartLine
    ON dbo.SparePartRequestLine (SparePartRequestId, ItemId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SparePartRequestLine_Item ON dbo.SparePartRequestLine (ItemId);
CREATE NONCLUSTERED INDEX IX_SparePartRequestLine_UnitOfMeasure ON dbo.SparePartRequestLine (UnitOfMeasureId);
GO
