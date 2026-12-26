SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Candidate (
    Id          BIGINT         NOT NULL IDENTITY(1,1),
    FullName    NVARCHAR(200)  NOT NULL,
    Email       NVARCHAR(256)  NULL,
    Phone       NVARCHAR(30)   NULL,
    Notes       NVARCHAR(1000) NULL,
    IsActive    BIT            NOT NULL CONSTRAINT DF_Candidate_IsActive DEFAULT 1,
    IsSimulated BIT            NOT NULL CONSTRAINT DF_Candidate_IsSimulated DEFAULT 0,
    IsDeleted   BIT            NOT NULL CONSTRAINT DF_Candidate_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)   NOT NULL CONSTRAINT DF_Candidate_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT         NOT NULL,
    UpdatedAt   DATETIME2(3)   NULL,
    UpdatedById BIGINT         NULL,
    RowVersion  ROWVERSION     NOT NULL,
    DeletedAt   DATETIME2(3)   NULL,
    DeletedById BIGINT         NULL,

    CONSTRAINT PK_Candidate PRIMARY KEY (Id),
    CONSTRAINT FK_Candidate_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Candidate_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Candidate_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE UNIQUE INDEX UX_Candidate_Email
    ON dbo.Candidate (Email)
    WHERE Email IS NOT NULL AND IsDeleted = 0;
CREATE NONCLUSTERED INDEX IX_Candidate_FullName ON dbo.Candidate (FullName);
GO
