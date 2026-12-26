SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ChecklistPoint (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    InspectionChecklistId BIGINT        NOT NULL,
    SequenceNo            INT           NOT NULL,
    Description           NVARCHAR(300) NOT NULL,
    AcceptanceCriteria    NVARCHAR(300) NULL,
    IsCritical            BIT           NOT NULL,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_ChecklistPoint_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_ChecklistPoint_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_ChecklistPoint PRIMARY KEY (Id),
    CONSTRAINT FK_ChecklistPoint_InspectionChecklistId FOREIGN KEY (InspectionChecklistId) REFERENCES dbo.InspectionChecklist(Id),
    CONSTRAINT FK_ChecklistPoint_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ChecklistPoint_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ChecklistPoint_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ChecklistPoint_InspectionChecklist ON dbo.ChecklistPoint (InspectionChecklistId);
GO
