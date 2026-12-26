SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Insert-only: no IsDeleted, no update columns, no RowVersion
CREATE TABLE dbo.AuditChangeDetail (
    Id              BIGINT         NOT NULL IDENTITY(1,1),
    AuditLogEntryId BIGINT         NOT NULL,
    FieldName       NVARCHAR(100)  NOT NULL,
    OldValue        NVARCHAR(1000) NULL,
    NewValue        NVARCHAR(1000) NULL,
    IsMasked        BIT            NOT NULL,  -- True for sensitive fields such as salary; values are then not stored
    CreatedAt       DATETIME2(3)   NOT NULL CONSTRAINT DF_AuditChangeDetail_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT         NOT NULL,

    CONSTRAINT PK_AuditChangeDetail PRIMARY KEY (Id),
    CONSTRAINT FK_AuditChangeDetail_AuditLogEntryId FOREIGN KEY (AuditLogEntryId) REFERENCES dbo.AuditLogEntry(Id),
    CONSTRAINT FK_AuditChangeDetail_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_AuditChange
    ON dbo.AuditChangeDetail (AuditLogEntryId);
GO
