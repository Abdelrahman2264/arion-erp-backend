SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_RiskAlert_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, Acknowledged, Resolved, Dismissed
-- Alerts raise notifications through an ERP process, not through the AI account
CREATE TABLE dbo.RiskAlert (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    RiskScoreId          BIGINT        NOT NULL,
    ThresholdScore       DECIMAL(5,2)  NOT NULL,
    RaisedAt             DATETIME2(3)  NOT NULL,
    RecommendedAction    NVARCHAR(300) NOT NULL,
    AcknowledgedAt       DATETIME2(3)  NULL,
    AcknowledgedById     BIGINT        NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_RiskAlert_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_RiskAlert_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_RiskAlert_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_RiskAlert PRIMARY KEY (Id),
    CONSTRAINT FK_RiskAlert_RiskScoreId FOREIGN KEY (RiskScoreId) REFERENCES dbo.RiskScore(Id),
    CONSTRAINT FK_RiskAlert_AcknowledgedById FOREIGN KEY (AcknowledgedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RiskAlert_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_RiskAlert_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_RiskAlert_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RiskAlert_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_RiskAlert_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE INDEX IX_RiskAlert
    ON dbo.RiskAlert (RiskScoreId);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_RiskAlert_AcknowledgedBy ON dbo.RiskAlert (AcknowledgedById) WHERE AcknowledgedById IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_RiskAlert_StatusDocumentTypeId_StatusId ON dbo.RiskAlert (StatusDocumentTypeId, StatusId);
GO
