SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.StatusHistoryEntry (
    Id                BIGINT        NOT NULL IDENTITY(1,1),
    DocumentTypeId    BIGINT        NOT NULL,
    RecordId          BIGINT        NOT NULL,  -- Polymorphic: no FK
    FromStatusId      BIGINT        NULL,
    ToStatusId        BIGINT        NOT NULL,
    ChangedAt         DATETIME2(3)  NOT NULL,
    Reason            NVARCHAR(500) NULL,
    SourceEventTypeId BIGINT        NULL,
    FactoryId         BIGINT        NULL,
    CreatedAt         DATETIME2(3)  NOT NULL CONSTRAINT DF_StatusHistoryEntry_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT        NOT NULL,  -- System events use the system account (Id = 1)

    CONSTRAINT PK_StatusHistoryEntry PRIMARY KEY (Id),
    CONSTRAINT FK_StatusHistoryEntry_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_StatusHistoryEntry_FromStatus FOREIGN KEY (DocumentTypeId, FromStatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_StatusHistoryEntry_ToStatus FOREIGN KEY (DocumentTypeId, ToStatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_StatusHistoryEntry_SourceEventTypeId FOREIGN KEY (SourceEventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_StatusHistoryEntry_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_StatusHistoryEntry_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_StatusHistory
    ON dbo.StatusHistoryEntry (DocumentTypeId, RecordId, ChangedAt);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_StatusHistoryEntry_Factory ON dbo.StatusHistoryEntry (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_StatusHistoryEntry_DocumentTypeId_FromStatusId ON dbo.StatusHistoryEntry (DocumentTypeId, FromStatusId);
CREATE NONCLUSTERED INDEX IX_StatusHistoryEntry_DocumentTypeId_ToStatusId ON dbo.StatusHistoryEntry (DocumentTypeId, ToStatusId);
CREATE NONCLUSTERED INDEX IX_StatusHistoryEntry_SourceEventType ON dbo.StatusHistoryEntry (SourceEventTypeId) WHERE SourceEventTypeId IS NOT NULL;
GO
