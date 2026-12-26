SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.NotificationRuleRecipient (
    Id                 BIGINT       NOT NULL IDENTITY(1,1),
    NotificationRuleId BIGINT       NOT NULL,
    RoleId             BIGINT       NOT NULL,
    IsDeleted          BIT          NOT NULL CONSTRAINT DF_NotificationRuleRecipient_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3) NOT NULL CONSTRAINT DF_NotificationRuleRecipient_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT       NOT NULL,
    UpdatedAt          DATETIME2(3) NULL,
    UpdatedById        BIGINT       NULL,
    RowVersion         ROWVERSION   NOT NULL,
    DeletedAt          DATETIME2(3) NULL,
    DeletedById        BIGINT       NULL,

    CONSTRAINT PK_NotificationRuleRecipient PRIMARY KEY (Id),
    CONSTRAINT FK_NotificationRuleRecipient_NotificationRuleId FOREIGN KEY (NotificationRuleId) REFERENCES dbo.NotificationRule(Id),
    CONSTRAINT FK_NotificationRuleRecipient_RoleId FOREIGN KEY (RoleId) REFERENCES dbo.Role(Id),
    CONSTRAINT FK_NotificationRuleRecipient_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationRuleRecipient_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_NotificationRuleRecipient_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_RuleRecipient
    ON dbo.NotificationRuleRecipient (NotificationRuleId, RoleId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_NotificationRuleRecipient_Role ON dbo.NotificationRuleRecipient (RoleId);
GO
