SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ApprovalTier (
    Id              BIGINT        NOT NULL IDENTITY(1,1),
    ApprovalTypeId  BIGINT        NOT NULL,
    StepNo          INT           NOT NULL,
    Name            NVARCHAR(100) NOT NULL,
    PermissionId    BIGINT        NOT NULL,  -- Approve permission an approver must hold
    BusinessLimitId BIGINT        NULL,      -- Maximum amount for this tier; NULL means no upper bound
    IsReviewOnly    BIT           NOT NULL,  -- Review step that does not approve
    IsActive        BIT           NOT NULL CONSTRAINT DF_ApprovalTier_IsActive DEFAULT 1,
    IsDeleted       BIT           NOT NULL CONSTRAINT DF_ApprovalTier_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3)  NOT NULL CONSTRAINT DF_ApprovalTier_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT        NOT NULL,
    UpdatedAt       DATETIME2(3)  NULL,
    UpdatedById     BIGINT        NULL,
    RowVersion      ROWVERSION    NOT NULL,
    DeletedAt       DATETIME2(3)  NULL,
    DeletedById     BIGINT        NULL,

    CONSTRAINT PK_ApprovalTier PRIMARY KEY (Id),
    CONSTRAINT FK_ApprovalTier_ApprovalTypeId FOREIGN KEY (ApprovalTypeId) REFERENCES dbo.ApprovalType(Id),
    CONSTRAINT FK_ApprovalTier_PermissionId FOREIGN KEY (PermissionId) REFERENCES dbo.Permission(Id),
    CONSTRAINT FK_ApprovalTier_BusinessLimitId FOREIGN KEY (BusinessLimitId) REFERENCES dbo.BusinessLimit(Id),
    CONSTRAINT FK_ApprovalTier_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalTier_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalTier_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ApprovalTier_Step
    ON dbo.ApprovalTier (ApprovalTypeId, StepNo)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ApprovalTier_BusinessLimit ON dbo.ApprovalTier (BusinessLimitId) WHERE BusinessLimitId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_ApprovalTier_Permission ON dbo.ApprovalTier (PermissionId);
GO
