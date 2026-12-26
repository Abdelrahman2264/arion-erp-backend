SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TaxDeterminationRule (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    TaxCategoryId BIGINT       NOT NULL,
    TaxStatusId   BIGINT       NOT NULL,
    Direction     NVARCHAR(10) NOT NULL,
    TaxCodeId     BIGINT       NOT NULL,
    IsActive      BIT          NOT NULL CONSTRAINT DF_TaxDeterminationRule_IsActive DEFAULT 1,
    IsDeleted     BIT          NOT NULL CONSTRAINT DF_TaxDeterminationRule_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_TaxDeterminationRule_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT       NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    UpdatedById   BIGINT       NULL,
    RowVersion    ROWVERSION   NOT NULL,
    DeletedAt     DATETIME2(3) NULL,
    DeletedById   BIGINT       NULL,

    CONSTRAINT PK_TaxDeterminationRule PRIMARY KEY (Id),
    CONSTRAINT CK_TaxDeterminationRule_Direction CHECK (Direction IN ('Sales','Purchase')),
    CONSTRAINT FK_TaxDeterminationRule_TaxCategoryId FOREIGN KEY (TaxCategoryId) REFERENCES dbo.TaxCategory(Id),
    CONSTRAINT FK_TaxDeterminationRule_TaxStatusId FOREIGN KEY (TaxStatusId) REFERENCES dbo.TaxStatus(Id),
    CONSTRAINT FK_TaxDeterminationRule_TaxCodeId FOREIGN KEY (TaxCodeId) REFERENCES dbo.TaxCode(Id),
    CONSTRAINT FK_TaxDeterminationRule_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxDeterminationRule_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TaxDeterminationRule_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TaxDeterminationRule_TaxCategoryId_TaxStatusId_Direction
    ON dbo.TaxDeterminationRule (TaxCategoryId, TaxStatusId, Direction)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TaxDeterminationRule_TaxStatus ON dbo.TaxDeterminationRule (TaxStatusId);
CREATE NONCLUSTERED INDEX IX_TaxDeterminationRule_TaxCode ON dbo.TaxDeterminationRule (TaxCodeId);
GO
