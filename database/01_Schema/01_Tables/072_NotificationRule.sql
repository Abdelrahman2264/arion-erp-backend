SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.NotificationRule (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    EventTypeId        BIGINT        NOT NULL,
    Name               NVARCHAR(150) NOT NULL,
    Channel            NVARCHAR(8)   NOT NULL,
    FactoryScope       NVARCHAR(16)  NOT NULL,
    IncludeRecordOwner BIT           NOT NULL,
    IncludeRequester   BIT           NOT NULL,
    IncludeAssignee    BIT           NOT NULL,
    IsMandatory        BIT           NOT NULL,
    TemplateId         BIGINT        NULL,
    IsActive           BIT           NOT NULL CONSTRAINT DF_NotificationRule_IsActive DEFAULT 1,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_NotificationRule_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_NotificationRule_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_NotificationRule PRIMARY KEY (Id),
    CONSTRAINT CK_NotificationRule_Channel CHECK (Channel IN ('InApp','Email','Both')),
    CONSTRAINT CK_NotificationRule_FactoryScope CHECK (FactoryScope IN ('ConcernedFactory','AllFactories')),
    CONSTRAINT FK_NotificationRule_EventTypeId FOREIGN KEY (EventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_NotificationRule_TemplateId FOREIGN KEY (TemplateId) REFERENCES dbo.NotificationTemplate(Id),
    CONSTRAINT FK_NotificationRule_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationRule_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationRule_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_NotificationRule_Template ON dbo.NotificationRule (TemplateId) WHERE TemplateId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_NotificationRule_EventType ON dbo.NotificationRule (EventTypeId);
GO
