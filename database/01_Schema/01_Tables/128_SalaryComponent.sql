SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.SalaryComponent (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    SalaryStructureId  BIGINT        NOT NULL,
    PayComponentTypeId BIGINT        NOT NULL,
    Amount             DECIMAL(18,2) NULL,  -- Fixed amount
    Percentage         DECIMAL(9,4)  NULL,  -- Percent of basic salary
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_SalaryComponent_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_SalaryComponent_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_SalaryComponent PRIMARY KEY (Id),
    CONSTRAINT CK_SalaryComponent_AmountOrPercentage CHECK ((Amount IS NOT NULL AND Percentage IS NULL) OR (Amount IS NULL AND Percentage IS NOT NULL)),
    CONSTRAINT FK_SalaryComponent_SalaryStructureId FOREIGN KEY (SalaryStructureId) REFERENCES dbo.SalaryStructure(Id),
    CONSTRAINT FK_SalaryComponent_PayComponentTypeId FOREIGN KEY (PayComponentTypeId) REFERENCES dbo.PayComponentType(Id),
    CONSTRAINT FK_SalaryComponent_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalaryComponent_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SalaryComponent_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SalaryComponent
    ON dbo.SalaryComponent (SalaryStructureId, PayComponentTypeId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SalaryComponent_PayComponentType ON dbo.SalaryComponent (PayComponentTypeId);
GO
