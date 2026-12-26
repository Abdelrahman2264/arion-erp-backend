SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_BankStatement_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
CREATE TABLE dbo.BankStatement (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    BankAccountId        BIGINT        NOT NULL,
    StatementNo          NVARCHAR(30)  NULL,
    PeriodStart          DATE          NOT NULL,
    PeriodEnd            DATE          NOT NULL,
    OpeningBalance       DECIMAL(18,2) NOT NULL,
    ClosingBalance       DECIMAL(18,2) NOT NULL,
    SourceFileName       NVARCHAR(260) NOT NULL,
    SourceFileChecksum   CHAR(64)      NOT NULL,
    AttachmentId         BIGINT        NULL,
    ImportedAt           DATETIME2(3)  NOT NULL,
    LineCount            INT           NOT NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_BankStatement_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_BankStatement_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_BankStatement_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_BankStatement PRIMARY KEY (Id),
    CONSTRAINT CK_BankStatement_PeriodEnd CHECK (PeriodEnd >= PeriodStart),
    CONSTRAINT FK_BankStatement_BankAccountId FOREIGN KEY (BankAccountId) REFERENCES dbo.BankAccount(Id),
    CONSTRAINT FK_BankStatement_AttachmentId FOREIGN KEY (AttachmentId) REFERENCES dbo.Attachment(Id),
    CONSTRAINT FK_BankStatement_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_BankStatement_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_BankStatement_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BankStatement_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_BankStatement_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_BankStatement_BankAccountId_SourceFileChecksum
    ON dbo.BankStatement (BankAccountId, SourceFileChecksum)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_BankStatement_Attachment ON dbo.BankStatement (AttachmentId) WHERE AttachmentId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_BankStatement_StatusDocumentTypeId_StatusId ON dbo.BankStatement (StatusDocumentTypeId, StatusId);
GO
