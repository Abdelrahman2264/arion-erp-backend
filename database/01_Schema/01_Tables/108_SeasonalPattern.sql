SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SeasonalPattern (
    Id               BIGINT       NOT NULL IDENTITY(1,1),
    ProductLineId    BIGINT       NOT NULL,
    AiModelVersionId BIGINT       NULL,
    MonthNo          TINYINT      NOT NULL,
    SeasonalIndex    DECIMAL(9,4) NOT NULL,
    IsDeleted        BIT          NOT NULL CONSTRAINT DF_SeasonalPattern_IsDeleted DEFAULT 0,
    CreatedAt        DATETIME2(3) NOT NULL CONSTRAINT DF_SeasonalPattern_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById      BIGINT       NOT NULL,
    UpdatedAt        DATETIME2(3) NULL,
    UpdatedById      BIGINT       NULL,
    RowVersion       ROWVERSION   NOT NULL,
    DeletedAt        DATETIME2(3) NULL,
    DeletedById      BIGINT       NULL,

    CONSTRAINT PK_SeasonalPattern PRIMARY KEY (Id),
    CONSTRAINT CK_SeasonalPattern_MonthNo CHECK (MonthNo BETWEEN 1 AND 12),
    CONSTRAINT FK_SeasonalPattern_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_SeasonalPattern_AiModelVersionId FOREIGN KEY (AiModelVersionId) REFERENCES dbo.AiModelVersion(Id),
    CONSTRAINT FK_SeasonalPattern_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SeasonalPattern_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SeasonalPattern_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SeasonalPattern
    ON dbo.SeasonalPattern (ProductLineId, AiModelVersionId, MonthNo)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SeasonalPattern_AiModelVersion ON dbo.SeasonalPattern (AiModelVersionId) WHERE AiModelVersionId IS NOT NULL;
GO
