SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SystemSetting (
    Id           BIGINT        NOT NULL IDENTITY(1,1),
    SettingKey   NVARCHAR(100) NOT NULL,
    SettingValue NVARCHAR(500) NOT NULL,
    ValueType    NVARCHAR(10)  NOT NULL,
    Description  NVARCHAR(300) NULL,
    IsSecret     BIT           NOT NULL,
    IsActive     BIT           NOT NULL CONSTRAINT DF_SystemSetting_IsActive DEFAULT 1,
    IsDeleted    BIT           NOT NULL CONSTRAINT DF_SystemSetting_IsDeleted DEFAULT 0,
    CreatedAt    DATETIME2(3)  NOT NULL CONSTRAINT DF_SystemSetting_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById  BIGINT        NOT NULL,
    UpdatedAt    DATETIME2(3)  NULL,
    UpdatedById  BIGINT        NULL,
    RowVersion   ROWVERSION    NOT NULL,
    DeletedAt    DATETIME2(3)  NULL,
    DeletedById  BIGINT        NULL,

    CONSTRAINT PK_SystemSetting PRIMARY KEY (Id),
    CONSTRAINT CK_SystemSetting_ValueType CHECK (ValueType IN ('String','Int','Bool','Decimal','Json')),
    CONSTRAINT FK_SystemSetting_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SystemSetting_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SystemSetting_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SystemSetting_SettingKey
    ON dbo.SystemSetting (SettingKey)
    WHERE IsDeleted = 0;
GO
