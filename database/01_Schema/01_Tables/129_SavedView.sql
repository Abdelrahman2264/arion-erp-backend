SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SavedView (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    UserAccountId      BIGINT        NOT NULL,
    ReportDefinitionId BIGINT        NOT NULL,
    Name               NVARCHAR(100) NOT NULL,
    FiltersJson        NVARCHAR(MAX) NOT NULL,
    IsDefault          BIT           NOT NULL,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_SavedView_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_SavedView_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_SavedView PRIMARY KEY (Id),
    CONSTRAINT CK_SavedView_FiltersJson CHECK (ISJSON(FiltersJson) = 1),
    CONSTRAINT FK_SavedView_UserAccountId FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SavedView_ReportDefinitionId FOREIGN KEY (ReportDefinitionId) REFERENCES dbo.ReportDefinition(Id),
    CONSTRAINT FK_SavedView_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SavedView_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SavedView_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SavedView
    ON dbo.SavedView (UserAccountId, ReportDefinitionId, Name)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SavedView_ReportDefinition ON dbo.SavedView (ReportDefinitionId);
GO
