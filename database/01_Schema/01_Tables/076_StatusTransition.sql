SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StatusTransition (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    DocumentTypeId       BIGINT       NOT NULL,
    FromStatusId         BIGINT       NOT NULL,
    ToStatusId           BIGINT       NOT NULL,
    RequiredPermissionId BIGINT       NULL,
    ApprovalTypeId       BIGINT       NULL,
    RequiresReason       BIT          NOT NULL,
    IsActive             BIT          NOT NULL CONSTRAINT DF_StatusTransition_IsActive DEFAULT 1,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_StatusTransition_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_StatusTransition_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_StatusTransition PRIMARY KEY (Id),
    CONSTRAINT CK_StatusTransition_Self CHECK (FromStatusId <> ToStatusId),
    CONSTRAINT FK_StatusTransition_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_StatusTransition_FromStatus FOREIGN KEY (DocumentTypeId, FromStatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_StatusTransition_ToStatus FOREIGN KEY (DocumentTypeId, ToStatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_StatusTransition_RequiredPermissionId FOREIGN KEY (RequiredPermissionId) REFERENCES dbo.Permission(Id),
    CONSTRAINT FK_StatusTransition_ApprovalTypeId FOREIGN KEY (ApprovalTypeId) REFERENCES dbo.ApprovalType(Id),
    CONSTRAINT FK_StatusTransition_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatusTransition_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_StatusTransition_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_StatusTransition_FromStatusId_ToStatusId
    ON dbo.StatusTransition (FromStatusId, ToStatusId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StatusTransition_ApprovalType ON dbo.StatusTransition (ApprovalTypeId) WHERE ApprovalTypeId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StatusTransition_DocumentTypeId_FromStatusId ON dbo.StatusTransition (DocumentTypeId, FromStatusId);
CREATE NONCLUSTERED INDEX IX_StatusTransition_DocumentTypeId_ToStatusId ON dbo.StatusTransition (DocumentTypeId, ToStatusId);
CREATE NONCLUSTERED INDEX IX_StatusTransition_RequiredPermission ON dbo.StatusTransition (RequiredPermissionId) WHERE RequiredPermissionId IS NOT NULL;
GO
