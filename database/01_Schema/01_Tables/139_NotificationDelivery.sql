SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Profile B: CreatedAt, UpdatedAt and RowVersion only (no audit user columns)
-- CK_NotificationDelivery_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Pending, Sent, Failed, Skipped
-- Failed emails are retried up to a limit stored in BusinessLimit
-- Can be filtered later to pending and failed rows
CREATE TABLE dbo.NotificationDelivery (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    NotificationId       BIGINT        NOT NULL,
    Channel              NVARCHAR(6)   NOT NULL,
    RecipientAddress     NVARCHAR(256) NULL,
    TemplateId           BIGINT        NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    AttemptCount         INT           NOT NULL,
    LastAttemptAt        DATETIME2(3)  NULL,
    NextAttemptAt        DATETIME2(3)  NULL,
    SentAt               DATETIME2(3)  NULL,
    LastError            NVARCHAR(500) NULL,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_NotificationDelivery_CreatedAt DEFAULT SYSUTCDATETIME(),
    UpdatedAt            DATETIME2(3)  NULL,
    RowVersion           ROWVERSION    NOT NULL,

    CONSTRAINT PK_NotificationDelivery PRIMARY KEY (Id),
    CONSTRAINT CK_NotificationDelivery_Channel CHECK (Channel IN ('InApp','Email')),
    CONSTRAINT FK_NotificationDelivery_NotificationId FOREIGN KEY (NotificationId) REFERENCES dbo.Notification(Id),
    CONSTRAINT FK_NotificationDelivery_TemplateId FOREIGN KEY (TemplateId) REFERENCES dbo.NotificationTemplate(Id),
    CONSTRAINT FK_NotificationDelivery_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_NotificationDelivery_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id)
);

CREATE INDEX IX_Delivery_Queue
    ON dbo.NotificationDelivery (NextAttemptAt);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_NotificationDelivery_Notification ON dbo.NotificationDelivery (NotificationId);
CREATE NONCLUSTERED INDEX IX_NotificationDelivery_Template ON dbo.NotificationDelivery (TemplateId) WHERE TemplateId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NotificationDelivery_StatusDocumentTypeId_StatusId ON dbo.NotificationDelivery (StatusDocumentTypeId, StatusId);
GO
