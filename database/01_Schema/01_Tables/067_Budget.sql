SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Budget_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
CREATE TABLE dbo.Budget (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    Code                 NVARCHAR(30)  NOT NULL,
    Name                 NVARCHAR(100) NOT NULL,
    FiscalYear           INT           NOT NULL,
    VersionNo            INT           NOT NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    ApprovedAt           DATETIME2(3)  NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_Budget_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_Budget_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_Budget_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_Budget PRIMARY KEY (Id),
    CONSTRAINT FK_Budget_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Budget_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Budget_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Budget_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Budget_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Budget_Code
    ON dbo.Budget (Code)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_Budget_FiscalYear_VersionNo
    ON dbo.Budget (FiscalYear, VersionNo)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Budget_StatusDocumentTypeId_StatusId ON dbo.Budget (StatusDocumentTypeId, StatusId);
GO
