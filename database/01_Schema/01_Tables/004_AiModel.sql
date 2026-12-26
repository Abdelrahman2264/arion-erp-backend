SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.AiModel (
    Id          BIGINT        NOT NULL IDENTITY(1,1),
    Code        NVARCHAR(40)  NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    Purpose     NVARCHAR(14)  NOT NULL,
    Description NVARCHAR(300) NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_AiModel_IsActive DEFAULT 1,
    IsDeleted   BIT           NOT NULL CONSTRAINT DF_AiModel_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)  NOT NULL CONSTRAINT DF_AiModel_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT        NOT NULL,
    UpdatedAt   DATETIME2(3)  NULL,
    UpdatedById BIGINT        NULL,
    RowVersion  ROWVERSION    NOT NULL,
    DeletedAt   DATETIME2(3)  NULL,
    DeletedById BIGINT        NULL,

    CONSTRAINT PK_AiModel PRIMARY KEY (Id),
    CONSTRAINT CK_AiModel_Purpose CHECK (Purpose IN ('DemandForecast', 'FaultClassifier','RiskScorer')),
    CONSTRAINT FK_AiModel_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AiModel_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AiModel_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_AiModel_Code
    ON dbo.AiModel (Code)
    WHERE IsDeleted = 0;
GO
