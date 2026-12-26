SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.ConfusionMatrixCell (
    Id                    BIGINT       NOT NULL IDENTITY(1,1),
    AiModelVersionId      BIGINT       NOT NULL,
    ActualDefectTypeId    BIGINT       NOT NULL,
    PredictedDefectTypeId BIGINT       NOT NULL,
    CellCount             INT          NOT NULL,
    IsDeleted             BIT          NOT NULL CONSTRAINT DF_ConfusionMatrixCell_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3) NOT NULL CONSTRAINT DF_ConfusionMatrixCell_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT       NOT NULL,
    UpdatedAt             DATETIME2(3) NULL,
    UpdatedById           BIGINT       NULL,
    RowVersion            ROWVERSION   NOT NULL,
    DeletedAt             DATETIME2(3) NULL,
    DeletedById           BIGINT       NULL,

    CONSTRAINT PK_ConfusionMatrixCell PRIMARY KEY (Id),
    CONSTRAINT CK_ConfusionMatrixCell_CellCount CHECK (CellCount >= 0),
    CONSTRAINT FK_ConfusionMatrixCell_AiModelVersionId FOREIGN KEY (AiModelVersionId) REFERENCES dbo.AiModelVersion(Id),
    CONSTRAINT FK_ConfusionMatrixCell_ActualDefectTypeId FOREIGN KEY (ActualDefectTypeId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_ConfusionMatrixCell_PredictedDefectTypeId FOREIGN KEY (PredictedDefectTypeId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_ConfusionMatrixCell_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ConfusionMatrixCell_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ConfusionMatrixCell_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ConfusionMatrix
    ON dbo.ConfusionMatrixCell (AiModelVersionId, ActualDefectTypeId, PredictedDefectTypeId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ConfusionMatrixCell_ActualDefectType ON dbo.ConfusionMatrixCell (ActualDefectTypeId);
CREATE NONCLUSTERED INDEX IX_ConfusionMatrixCell_PredictedDefectType ON dbo.ConfusionMatrixCell (PredictedDefectTypeId);
GO
