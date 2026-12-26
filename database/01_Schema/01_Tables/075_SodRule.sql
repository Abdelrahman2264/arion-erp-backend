SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SodRule (
    Id                     BIGINT        NOT NULL IDENTITY(1,1),
    ApprovalTypeId         BIGINT        NOT NULL,
    ConflictingEventTypeId BIGINT        NOT NULL,
    Scope                  NVARCHAR(15)  NOT NULL,
    Description            NVARCHAR(300) NULL,
    IsActive               BIT           NOT NULL CONSTRAINT DF_SodRule_IsActive DEFAULT 1,
    IsDeleted              BIT           NOT NULL CONSTRAINT DF_SodRule_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3)  NOT NULL CONSTRAINT DF_SodRule_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT        NOT NULL,
    UpdatedAt              DATETIME2(3)  NULL,
    UpdatedById            BIGINT        NULL,
    RowVersion             ROWVERSION    NOT NULL,
    DeletedAt              DATETIME2(3)  NULL,
    DeletedById            BIGINT        NULL,

    CONSTRAINT PK_SodRule PRIMARY KEY (Id),
    CONSTRAINT CK_SodRule_Scope CHECK (Scope IN ('SameRecord','SamePeriod')),
    CONSTRAINT FK_SodRule_ApprovalTypeId FOREIGN KEY (ApprovalTypeId) REFERENCES dbo.ApprovalType(Id),
    CONSTRAINT FK_SodRule_ConflictingEventTypeId FOREIGN KEY (ConflictingEventTypeId) REFERENCES dbo.EventType(Id),
    CONSTRAINT FK_SodRule_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SodRule_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SodRule_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SodRule_ApprovalType ON dbo.SodRule (ApprovalTypeId);
CREATE NONCLUSTERED INDEX IX_SodRule_ConflictingEventType ON dbo.SodRule (ConflictingEventTypeId);
GO
