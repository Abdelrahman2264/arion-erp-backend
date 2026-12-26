SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.DefectType (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    ParentDefectTypeId BIGINT        NULL,
    Code               NVARCHAR(30)  NOT NULL,
    Name               NVARCHAR(100) NOT NULL,
    Level              TINYINT       NOT NULL,
    IsActive           BIT           NOT NULL CONSTRAINT DF_DefectType_IsActive DEFAULT 1,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_DefectType_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_DefectType_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_DefectType PRIMARY KEY (Id),
    CONSTRAINT FK_DefectType_DefectType FOREIGN KEY (ParentDefectTypeId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_DefectType_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DefectType_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_DefectType_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_DefectType_Code
    ON dbo.DefectType (Code)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_DefectType_ParentDefectType ON dbo.DefectType (ParentDefectTypeId) WHERE ParentDefectTypeId IS NOT NULL;
GO
