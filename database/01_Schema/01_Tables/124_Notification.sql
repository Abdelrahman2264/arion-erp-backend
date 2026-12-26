SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Used for the unread count
CREATE TABLE dbo.Notification (
    Id             BIGINT         NOT NULL IDENTITY(1,1),
    RecipientId    BIGINT         NOT NULL,
    EventTypeId    BIGINT         NOT NULL,
    DocumentTypeId BIGINT         NULL,
    RecordId       BIGINT         NULL,  -- Polymorphic: no FK
    FactoryId      BIGINT         NULL,
    Title          NVARCHAR(200)  NOT NULL,
    Body           NVARCHAR(2000) NOT NULL,
    Severity       NVARCHAR(8)    NOT NULL,
    IsRead         BIT            NOT NULL,
    ReadAt         DATETIME2(3)   NULL,
    IsDeleted      BIT            NOT NULL CONSTRAINT DF_Notification_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3)   NOT NULL CONSTRAINT DF_Notification_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT         NOT NULL,
    UpdatedAt      DATETIME2(3)   NULL,
    UpdatedById    BIGINT         NULL,
    RowVersion     ROWVERSION     NOT NULL,
    DeletedAt      DATETIME2(3)   NULL,
    DeletedById    BIGINT         NULL,

    CONSTRAINT PK_Notification PRIMARY KEY (Id),
    CONSTRAINT CK_Notification_Severity CHECK (Severity IN ('Info','Warning','Critical')),
    CONSTRAINT FK_Notification_RecipientId FOREIGN KEY (RecipientId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Notification_EventTypeId FOREIGN KEY (EventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_Notification_DocumentTypeId FOREIGN KEY (DocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Notification_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Notification_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Notification_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Notification_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_Notification_Recipient
    ON dbo.Notification (RecipientId, IsRead, CreatedAt);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Notification_Factory ON dbo.Notification (FactoryId) WHERE FactoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Notification_EventType ON dbo.Notification (EventTypeId);
CREATE NONCLUSTERED INDEX IX_Notification_DocumentType ON dbo.Notification (DocumentTypeId) WHERE DocumentTypeId IS NOT NULL;
GO
