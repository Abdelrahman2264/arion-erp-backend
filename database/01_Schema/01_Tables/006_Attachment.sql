SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Attachment (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    FileName        NVARCHAR(260) NOT NULL,
    ContentType     NVARCHAR(150) NOT NULL,
    SizeBytes       BIGINT        NOT NULL,
    StorageProvider NVARCHAR(30)  NOT NULL,
    StorageKey      NVARCHAR(500) NOT NULL,
    ChecksumSha256  CHAR(64)  NOT NULL,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_Attachment_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_Attachment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_Attachment PRIMARY KEY (Id),
    CONSTRAINT FK_Attachment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Attachment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Attachment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);
GO
