SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: no IsDeleted, no update columns, no RowVersion
-- Optional module
CREATE TABLE dbo.ErrorLogEntry (
    Id                     BIGINT         NOT NULL IDENTITY(1,1),
    OccurredAt             DATETIME2(3)   NOT NULL,
    Source                 NVARCHAR(40)   NOT NULL,  -- E.g. AiService, MailService, Scheduler, Api
    Severity               NVARCHAR(7)    NOT NULL,
    Message                NVARCHAR(1000) NOT NULL,
    Details                NVARCHAR(MAX)  NULL,
    AiJobId                BIGINT         NULL,
    NotificationDeliveryId BIGINT         NULL,
    CorrelationId          NVARCHAR(64)   NULL,
    CreatedAt              DATETIME2(3)   NOT NULL CONSTRAINT DF_ErrorLogEntry_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT         NOT NULL,

    CONSTRAINT PK_ErrorLogEntry PRIMARY KEY (Id),
    CONSTRAINT CK_ErrorLogEntry_Severity CHECK (Severity IN ('Warning','Error','Fatal')),
    CONSTRAINT FK_ErrorLogEntry_AiJobId FOREIGN KEY (AiJobId) REFERENCES dbo.AiJob(Id),
    CONSTRAINT FK_ErrorLogEntry_NotificationDeliveryId FOREIGN KEY (NotificationDeliveryId) REFERENCES dbo.NotificationDelivery(Id),
    CONSTRAINT FK_ErrorLogEntry_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_ErrorLog
    ON dbo.ErrorLogEntry (OccurredAt, Severity);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ErrorLogEntry_AiJob ON dbo.ErrorLogEntry (AiJobId) WHERE AiJobId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ErrorLogEntry_NotificationDelivery ON dbo.ErrorLogEntry (NotificationDeliveryId) WHERE NotificationDeliveryId IS NOT NULL;
GO
