SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_AssetDisposal_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Requested, Approved, Rejected, Posted
-- TRIGGER: at most one non-Rejected disposal per FixedAssetId
CREATE TABLE dbo.AssetDisposal (
    Id                         BIGINT        NOT NULL IDENTITY(1,1),
    DisposalNumber             NVARCHAR(30)  NOT NULL,
    FixedAssetId               BIGINT        NOT NULL,
    DisposalDate               DATE          NOT NULL,
    DisposalType               NVARCHAR(5)   NOT NULL,
    ProceedsBase               DECIMAL(18,2) NOT NULL,
    NetBookValueAtDisposalBase DECIMAL(18,2) NOT NULL,
    GainLossBase               AS (ProceedsBase - NetBookValueAtDisposalBase) PERSISTED,
    Reason                     NVARCHAR(300) NULL,
    JournalEntryId             BIGINT        NULL,
    StatusDocumentTypeId       BIGINT        NOT NULL,
    StatusId                   BIGINT        NOT NULL,
    IsSimulated                BIT           NOT NULL CONSTRAINT DF_AssetDisposal_IsSimulated DEFAULT 0,
    IsDeleted                  BIT           NOT NULL CONSTRAINT DF_AssetDisposal_IsDeleted DEFAULT 0,
    CreatedAt                  DATETIME2(3)  NOT NULL CONSTRAINT DF_AssetDisposal_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById                BIGINT        NOT NULL,
    UpdatedAt                  DATETIME2(3)  NULL,
    UpdatedById                BIGINT        NULL,
    RowVersion                 ROWVERSION    NOT NULL,
    DeletedAt                  DATETIME2(3)  NULL,
    DeletedById                BIGINT        NULL,

    CONSTRAINT PK_AssetDisposal PRIMARY KEY (Id),
    CONSTRAINT CK_AssetDisposal_DisposalType CHECK (DisposalType IN ('Sale','Scrap')),
    CONSTRAINT FK_AssetDisposal_FixedAssetId FOREIGN KEY (FixedAssetId) REFERENCES dbo.FixedAsset(Id),
    CONSTRAINT FK_AssetDisposal_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_AssetDisposal_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_AssetDisposal_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_AssetDisposal_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AssetDisposal_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AssetDisposal_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AssetDisposal_Number
    ON dbo.AssetDisposal (DisposalNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_AssetDisposal_FixedAsset ON dbo.AssetDisposal (FixedAssetId);
CREATE NONCLUSTERED INDEX IX_AssetDisposal_JournalEntry ON dbo.AssetDisposal (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_AssetDisposal_StatusDocumentTypeId_StatusId ON dbo.AssetDisposal (StatusDocumentTypeId, StatusId);
GO
