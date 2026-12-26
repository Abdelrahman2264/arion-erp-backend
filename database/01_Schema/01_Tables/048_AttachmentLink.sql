SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.AttachmentLink (
    Id             BIGINT       NOT NULL IDENTITY(1,1),
    AttachmentId   BIGINT       NOT NULL,
    DocumentTypeId BIGINT       NOT NULL,
    RecordId       BIGINT       NOT NULL,
    Purpose        NVARCHAR(50) NULL,
    SortOrder      INT          NOT NULL,
    IsDeleted      BIT          NOT NULL CONSTRAINT DF_AttachmentLink_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3) NOT NULL CONSTRAINT DF_AttachmentLink_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT       NOT NULL,
    UpdatedAt      DATETIME2(3) NULL,
    UpdatedById    BIGINT       NULL,
    RowVersion     ROWVERSION   NOT NULL,
    DeletedAt      DATETIME2(3) NULL,
    DeletedById    BIGINT       NULL,

    CONSTRAINT PK_AttachmentLink PRIMARY KEY (Id),
    CONSTRAINT FK_AttachmentLink_AttachmentId FOREIGN KEY (AttachmentId) REFERENCES dbo.Attachment(Id),
    CONSTRAINT FK_AttachmentLink_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_AttachmentLink_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AttachmentLink_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AttachmentLink_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AttachmentLink_AttachmentId_DocumentTypeId_RecordId
    ON dbo.AttachmentLink (AttachmentId, DocumentTypeId, RecordId)
    WHERE IsDeleted = 0;

CREATE INDEX IX_AttachmentLink_Record
    ON dbo.AttachmentLink (DocumentTypeId, RecordId);
GO
