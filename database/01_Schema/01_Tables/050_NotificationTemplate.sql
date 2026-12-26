SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.NotificationTemplate (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    EventTypeId          BIGINT        NOT NULL,
    Channel              NVARCHAR(5)   NOT NULL,
    LanguageCode         NVARCHAR(10)  NOT NULL CONSTRAINT DF_NotificationTemplate_LanguageCode DEFAULT 'en',
    SubjectTemplate      NVARCHAR(200) NOT NULL,
    BodyTemplate         NVARCHAR(MAX) NOT NULL,
    BrandingAttachmentId BIGINT        NULL,
    IsActive             BIT           NOT NULL CONSTRAINT DF_NotificationTemplate_IsActive DEFAULT 1,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_NotificationTemplate_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_NotificationTemplate_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_NotificationTemplate PRIMARY KEY (Id),
    CONSTRAINT CK_NotificationTemplate_Channel CHECK (Channel IN ('InApp','Email')),
    CONSTRAINT FK_NotificationTemplate_EventTypeId FOREIGN KEY (EventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_NotificationTemplate_BrandingAttachmentId FOREIGN KEY (BrandingAttachmentId) REFERENCES dbo.Attachment(Id),
    CONSTRAINT FK_NotificationTemplate_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationTemplate_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationTemplate_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_NotificationTemplate_EventTypeId_Channel_LanguageCode
    ON dbo.NotificationTemplate (EventTypeId, Channel, LanguageCode)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_NotificationTemplate_BrandingAttachment ON dbo.NotificationTemplate (BrandingAttachmentId) WHERE BrandingAttachmentId IS NOT NULL;
GO
