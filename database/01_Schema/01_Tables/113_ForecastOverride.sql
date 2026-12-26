SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_ForecastOverride_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Requested, Approved, Rejected, Withdrawn
-- TRIGGER: at most one Requested or Approved override per ForecastValueId; the requester cannot approve
CREATE TABLE dbo.ForecastOverride (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    ForecastValueId      BIGINT        NOT NULL,
    RequestedQuantity    DECIMAL(18,3) NOT NULL,
    Reason               NVARCHAR(500) NOT NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    ApprovedAt           DATETIME2(3)  NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_ForecastOverride_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_ForecastOverride_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_ForecastOverride_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_ForecastOverride PRIMARY KEY (Id),
    CONSTRAINT FK_ForecastOverride_ForecastValueId FOREIGN KEY (ForecastValueId) REFERENCES dbo.ForecastValue(Id),
    CONSTRAINT FK_ForecastOverride_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ForecastOverride_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_ForecastOverride_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastOverride_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ForecastOverride_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ForecastOverride_ForecastValue ON dbo.ForecastOverride (ForecastValueId);
CREATE NONCLUSTERED INDEX IX_ForecastOverride_StatusDocumentTypeId_StatusId ON dbo.ForecastOverride (StatusDocumentTypeId, StatusId);
GO
