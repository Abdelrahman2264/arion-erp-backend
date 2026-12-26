SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.DashboardWidget (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    DashboardId        BIGINT        NOT NULL,
    ReportDefinitionId BIGINT        NOT NULL,
    Title              NVARCHAR(100) NOT NULL,
    WidgetType         NVARCHAR(5)   NOT NULL,
    SortOrder          INT           NOT NULL,
    ConfigJson         NVARCHAR(MAX) NULL,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_DashboardWidget_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_DashboardWidget_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_DashboardWidget PRIMARY KEY (Id),
    CONSTRAINT CK_DashboardWidget_WidgetType CHECK (WidgetType IN ('Kpi','Chart','Table')),
    CONSTRAINT FK_DashboardWidget_DashboardId FOREIGN KEY (DashboardId) REFERENCES dbo.Dashboard(Id),
    CONSTRAINT FK_DashboardWidget_ReportDefinitionId FOREIGN KEY (ReportDefinitionId) REFERENCES dbo.ReportDefinition(Id),
    CONSTRAINT FK_DashboardWidget_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DashboardWidget_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DashboardWidget_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DashboardWidget_Dashboard ON dbo.DashboardWidget (DashboardId);
CREATE NONCLUSTERED INDEX IX_DashboardWidget_ReportDefinition ON dbo.DashboardWidget (ReportDefinitionId);
GO
