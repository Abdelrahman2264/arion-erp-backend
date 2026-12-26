SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Activity (
    Id             BIGINT         NOT NULL IDENTITY(1,1),
    ActivityTypeId BIGINT         NOT NULL,  -- Call, Meeting, Email
    LeadId         BIGINT         NULL,
    OpportunityId  BIGINT         NULL,
    Subject        NVARCHAR(200)  NOT NULL,
    Notes          NVARCHAR(2000) NULL,
    ActivityDate   DATETIME2(3)   NOT NULL,
    OwnerId        BIGINT         NOT NULL,
    IsDeleted      BIT            NOT NULL CONSTRAINT DF_Activity_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3)   NOT NULL CONSTRAINT DF_Activity_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT         NOT NULL,
    UpdatedAt      DATETIME2(3)   NULL,
    UpdatedById    BIGINT         NULL,
    RowVersion     ROWVERSION     NOT NULL,
    DeletedAt      DATETIME2(3)   NULL,
    DeletedById    BIGINT         NULL,

    CONSTRAINT PK_Activity PRIMARY KEY (Id),
    CONSTRAINT CK_Activity_Subject CHECK ((LeadId IS NOT NULL AND OpportunityId IS NULL) OR (LeadId IS NULL AND OpportunityId IS NOT NULL)),
    CONSTRAINT FK_Activity_ActivityTypeId FOREIGN KEY (ActivityTypeId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_Activity_LeadId FOREIGN KEY (LeadId) REFERENCES dbo.Lead(Id),
    CONSTRAINT FK_Activity_OpportunityId FOREIGN KEY (OpportunityId) REFERENCES dbo.Opportunity(Id),
    CONSTRAINT FK_Activity_OwnerId FOREIGN KEY (OwnerId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Activity_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Activity_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Activity_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Activity_Lead ON dbo.Activity (LeadId) WHERE LeadId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Activity_Opportunity ON dbo.Activity (OpportunityId) WHERE OpportunityId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Activity_OwnerId_ActivityDate ON dbo.Activity (OwnerId, ActivityDate);
CREATE NONCLUSTERED INDEX IX_Activity_ActivityDate ON dbo.Activity (ActivityDate);
CREATE NONCLUSTERED INDEX IX_Activity_ActivityType ON dbo.Activity (ActivityTypeId);
GO
