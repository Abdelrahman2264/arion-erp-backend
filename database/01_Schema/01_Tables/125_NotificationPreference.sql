SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Mandatory notification rules ignore this preference
CREATE TABLE dbo.NotificationPreference (
    Id            BIGINT       NOT NULL IDENTITY(1,1),
    UserAccountId BIGINT       NOT NULL,
    EventTypeId   BIGINT       NOT NULL,
    EmailEnabled  BIT          NOT NULL,
    IsDeleted     BIT          NOT NULL CONSTRAINT DF_NotificationPreference_IsDeleted DEFAULT 0,
    CreatedAt     DATETIME2(3) NOT NULL CONSTRAINT DF_NotificationPreference_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById   BIGINT       NOT NULL,
    UpdatedAt     DATETIME2(3) NULL,
    UpdatedById   BIGINT       NULL,
    RowVersion    ROWVERSION   NOT NULL,
    DeletedAt     DATETIME2(3) NULL,
    DeletedById   BIGINT       NULL,

    CONSTRAINT PK_NotificationPreference PRIMARY KEY (Id),
    CONSTRAINT FK_NotificationPreference_UserAccountId FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationPreference_EventTypeId FOREIGN KEY (EventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_NotificationPreference_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationPreference_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationPreference_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_NotificationPreference
    ON dbo.NotificationPreference (UserAccountId, EventTypeId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_NotificationPreference_EventType ON dbo.NotificationPreference (EventTypeId);
GO
