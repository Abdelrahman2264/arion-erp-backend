SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: no IsDeleted, no update columns, no RowVersion
-- Application accounts get no update or delete permission on this table
CREATE TABLE dbo.AuditLogEntry (
    Id                  BIGINT        NOT NULL IDENTITY(1,1),
    OccurredAt          DATETIME2(3)  NOT NULL,
    EventTypeId         BIGINT        NOT NULL,
    DocumentTypeId      BIGINT        NULL,
    RecordId            BIGINT        NULL,      -- Polymorphic: no FK (points at the ledger row for stock movements and postings)
    TargetUserAccountId BIGINT        NULL,      -- Role changes, deactivations, lockouts
    FactoryId           BIGINT        NULL,
    SessionId           BIGINT        NULL,
    Platform            NVARCHAR(10)  NULL,
    IpAddress           NVARCHAR(45)  NULL,
    Outcome             NVARCHAR(7)   NOT NULL,
    Summary             NVARCHAR(500) NULL,
    CreatedAt           DATETIME2(3)  NOT NULL CONSTRAINT DF_AuditLogEntry_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById         BIGINT        NOT NULL,  -- System events use the system account (Id = 1)

    CONSTRAINT PK_AuditLogEntry PRIMARY KEY (Id),
    CONSTRAINT CK_AuditLogEntry_Outcome CHECK (Outcome IN ('Success','Blocked','Failed')),
    CONSTRAINT FK_AuditLogEntry_EventTypeId FOREIGN KEY (EventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_AuditLogEntry_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_AuditLogEntry_TargetUserAccountId FOREIGN KEY (TargetUserAccountId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AuditLogEntry_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_AuditLogEntry_SessionId FOREIGN KEY (SessionId) REFERENCES dbo.Session(Id),
    CONSTRAINT FK_AuditLogEntry_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_AuditLog
    ON dbo.AuditLogEntry (OccurredAt);

CREATE INDEX IX_AuditLog_Event
    ON dbo.AuditLogEntry (EventTypeId, OccurredAt);

CREATE INDEX IX_AuditLog_Record
    ON dbo.AuditLogEntry (DocumentTypeId, RecordId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_AuditLogEntry_TargetUserAccount ON dbo.AuditLogEntry (TargetUserAccountId) WHERE TargetUserAccountId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AuditLogEntry_Factory ON dbo.AuditLogEntry (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AuditLogEntry_Session ON dbo.AuditLogEntry (SessionId) WHERE SessionId IS NOT NULL;
GO
