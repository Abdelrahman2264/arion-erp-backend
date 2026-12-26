SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SlaPolicy (
    Id                BIGINT       NOT NULL IDENTITY(1,1),
    PriorityId        BIGINT       NOT NULL,
    ResponseMinutes   INT          NOT NULL,
    ResolutionMinutes INT          NOT NULL,
    WarningPercent    DECIMAL(5,2) NOT NULL,
    IsActive          BIT          NOT NULL CONSTRAINT DF_SlaPolicy_IsActive DEFAULT 1,
    IsDeleted         BIT          NOT NULL CONSTRAINT DF_SlaPolicy_IsDeleted DEFAULT 0,
    CreatedAt         DATETIME2(3) NOT NULL CONSTRAINT DF_SlaPolicy_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById       BIGINT       NOT NULL,
    UpdatedAt         DATETIME2(3) NULL,
    UpdatedById       BIGINT       NULL,
    RowVersion        ROWVERSION   NOT NULL,
    DeletedAt         DATETIME2(3) NULL,
    DeletedById       BIGINT       NULL,

    CONSTRAINT PK_SlaPolicy PRIMARY KEY (Id),
    CONSTRAINT CK_SlaPolicy_Values CHECK (ResponseMinutes > 0 AND ResolutionMinutes >= ResponseMinutes AND WarningPercent BETWEEN 1 AND 99),
    CONSTRAINT FK_SlaPolicy_PriorityId FOREIGN KEY (PriorityId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_SlaPolicy_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SlaPolicy_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SlaPolicy_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SlaPolicy_PriorityId
    ON dbo.SlaPolicy (PriorityId)
    WHERE IsDeleted = 0;
GO
