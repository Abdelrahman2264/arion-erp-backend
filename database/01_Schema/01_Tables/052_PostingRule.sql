SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PostingRule (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    Code                 NVARCHAR(60)  NOT NULL,
    Name                 NVARCHAR(150) NOT NULL,
    EventTypeId          BIGINT        NOT NULL,
    SourceDocumentTypeId BIGINT        NULL,
    ConditionCode        NVARCHAR(60)  NULL,
    EffectiveFrom        DATE          NOT NULL,
    EffectiveTo          DATE          NULL,
    Description          NVARCHAR(300) NULL,
    IsActive             BIT           NOT NULL CONSTRAINT DF_PostingRule_IsActive DEFAULT 1,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_PostingRule_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_PostingRule_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_PostingRule PRIMARY KEY (Id),
    CONSTRAINT FK_PostingRule_EventTypeId FOREIGN KEY (EventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_PostingRule_SourceDocumentTypeId FOREIGN KEY (SourceDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_PostingRule_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PostingRule_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PostingRule_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PostingRule_Code
    ON dbo.PostingRule (Code)
    WHERE IsDeleted = 0;

CREATE UNIQUE INDEX UX_PostingRule_EventTypeId_ConditionCode_EffectiveFrom
    ON dbo.PostingRule (EventTypeId, ConditionCode, EffectiveFrom)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_PostingRule_SourceDocumentType ON dbo.PostingRule (SourceDocumentTypeId) WHERE SourceDocumentTypeId IS NOT NULL;
GO
