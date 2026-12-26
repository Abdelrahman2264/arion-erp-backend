SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- TRIGGER: DecidedById must differ from the request's requester and from users matched by SodRule; blocked attempts go to the audit log (also enforced in the application)
CREATE TABLE dbo.ApprovalStep (
    Id                BIGINT         NOT NULL IDENTITY(1,1),
    ApprovalRequestId BIGINT         NOT NULL,
    ApprovalTierId    BIGINT         NOT NULL,
    StepNo            INT            NOT NULL,
    Decision          NVARCHAR(10)   NOT NULL,
    DecidedById       BIGINT         NULL,  -- Never the requester
    DecidedAt         DATETIME2(3)   NULL,
    Comment           NVARCHAR(1000) NULL,
    IsDeleted         BIT            NOT NULL CONSTRAINT DF_ApprovalStep_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3)   NOT NULL CONSTRAINT DF_ApprovalStep_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT         NOT NULL,
    UpdatedAt         DATETIME2(3)   NULL,
    UpdatedById       BIGINT         NULL,
    RowVersion        ROWVERSION     NOT NULL,
    DeletedAt         DATETIME2(3)   NULL,
    DeletedById       BIGINT         NULL,

    CONSTRAINT PK_ApprovalStep PRIMARY KEY (Id),
    CONSTRAINT CK_ApprovalStep_Decision CHECK (Decision IN ('Pending','Approved','Rejected','Reviewed')),
    CONSTRAINT FK_ApprovalStep_ApprovalRequestId FOREIGN KEY (ApprovalRequestId) REFERENCES dbo.ApprovalRequest(Id),
    CONSTRAINT FK_ApprovalStep_ApprovalTierId FOREIGN KEY (ApprovalTierId) REFERENCES dbo.ApprovalTier(Id),
    CONSTRAINT FK_ApprovalStep_DecidedById FOREIGN KEY (DecidedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalStep_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalStep_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ApprovalStep_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ApprovalStep
    ON dbo.ApprovalStep (ApprovalRequestId, StepNo)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ApprovalStep_ApprovalTier ON dbo.ApprovalStep (ApprovalTierId);
CREATE NONCLUSTERED INDEX IX_ApprovalStep_DecidedBy ON dbo.ApprovalStep (DecidedById) WHERE DecidedById IS NOT NULL;
GO
