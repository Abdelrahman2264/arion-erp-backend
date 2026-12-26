SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ReturnReceiptLine (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    ReturnReceiptId      BIGINT        NOT NULL,
    CustomerReturnLineId BIGINT        NOT NULL,
    UnitId               BIGINT        NOT NULL,
    ConditionNotes       NVARCHAR(500) NULL,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_ReturnReceiptLine_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_ReturnReceiptLine_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_ReturnReceiptLine PRIMARY KEY (Id),
    CONSTRAINT FK_ReturnReceiptLine_ReturnReceiptId FOREIGN KEY (ReturnReceiptId) REFERENCES dbo.ReturnReceipt(Id),
    CONSTRAINT FK_ReturnReceiptLine_CustomerReturnLineId FOREIGN KEY (CustomerReturnLineId) REFERENCES dbo.CustomerReturnLine(Id),
    CONSTRAINT FK_ReturnReceiptLine_UnitId FOREIGN KEY (UnitId) REFERENCES dbo.Unit(Id),
    CONSTRAINT FK_ReturnReceiptLine_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReturnReceiptLine_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReturnReceiptLine_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ReturnReceiptLine_ReturnReceipt ON dbo.ReturnReceiptLine (ReturnReceiptId);
CREATE NONCLUSTERED INDEX IX_ReturnReceiptLine_CustomerReturnLine ON dbo.ReturnReceiptLine (CustomerReturnLineId);
CREATE NONCLUSTERED INDEX IX_ReturnReceiptLine_Unit ON dbo.ReturnReceiptLine (UnitId);
GO
