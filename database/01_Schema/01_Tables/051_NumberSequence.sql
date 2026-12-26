SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.NumberSequence (
    Id             BIGINT       NOT NULL IDENTITY(1,1),
    DocumentTypeId BIGINT       NOT NULL,
    ProductLineId  BIGINT       NULL,
    FiscalYear     INT          NULL,
    Prefix         NVARCHAR(20) NOT NULL,
    Padding        TINYINT      NOT NULL,
    NextValue      BIGINT       NOT NULL,
    ResetPolicy    NVARCHAR(10) NOT NULL,
    IsDeleted      BIT          NOT NULL CONSTRAINT DF_NumberSequence_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3) NOT NULL CONSTRAINT DF_NumberSequence_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT       NOT NULL,
    UpdatedAt      DATETIME2(3) NULL,
    UpdatedById    BIGINT       NULL,
    RowVersion     ROWVERSION   NOT NULL,
    DeletedAt      DATETIME2(3) NULL,
    DeletedById    BIGINT       NULL,

    CONSTRAINT PK_NumberSequence PRIMARY KEY (Id),
    CONSTRAINT CK_NumberSequence_Reset CHECK (ResetPolicy IN ('None','Yearly','Monthly')),
    CONSTRAINT FK_NumberSequence_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_NumberSequence_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_NumberSequence_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NumberSequence_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NumberSequence_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- One counter per document type / product line / year (NULLs count as equal here,
-- so a series with no product line or no year can exist only once)
CREATE UNIQUE INDEX UX_NumberSequence_Scope
    ON dbo.NumberSequence (DocumentTypeId, ProductLineId, FiscalYear)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_NumberSequence_ProductLine ON dbo.NumberSequence (ProductLineId) WHERE ProductLineId IS NOT NULL;
GO
