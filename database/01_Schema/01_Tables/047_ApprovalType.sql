SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ApprovalType (
    Id             BIGINT        NOT NULL IDENTITY(1,1),
    Code           NVARCHAR(60)  NOT NULL,
    Name           NVARCHAR(150) NOT NULL,
    DocumentTypeId BIGINT        NOT NULL,
    RequiresReason BIT           NOT NULL,
    Description    NVARCHAR(300) NULL,
    IsActive       BIT           NOT NULL CONSTRAINT DF_ApprovalType_IsActive DEFAULT 1,
    IsDeleted      BIT           NOT NULL CONSTRAINT DF_ApprovalType_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3)  NOT NULL CONSTRAINT DF_ApprovalType_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT        NOT NULL,
    UpdatedAt      DATETIME2(3)  NULL,
    UpdatedById    BIGINT        NULL,
    RowVersion     ROWVERSION    NOT NULL,
    DeletedAt      DATETIME2(3)  NULL,
    DeletedById    BIGINT        NULL,

    CONSTRAINT PK_ApprovalType PRIMARY KEY (Id),
    CONSTRAINT FK_ApprovalType_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ApprovalType_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalType_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalType_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ApprovalType_Code
    ON dbo.ApprovalType (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ApprovalType_DocumentType ON dbo.ApprovalType (DocumentTypeId);
GO
