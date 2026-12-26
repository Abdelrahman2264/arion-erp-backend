SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Vacancy_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Open, OnHold, Filled, Closed
CREATE TABLE dbo.Vacancy (
    Id                   BIGINT         NOT NULL IDENTITY(1,1),
    VacancyNumber        NVARCHAR(30)   NOT NULL,
    DepartmentId         BIGINT         NOT NULL,
    FactoryId            BIGINT         NOT NULL,
    PositionId           BIGINT         NOT NULL,
    OpenPositions        INT            NOT NULL,
    Description          NVARCHAR(1000) NULL,
    OpenedOn             DATE           NOT NULL,
    ClosesOn             DATE           NULL,
    StatusDocumentTypeId BIGINT         NOT NULL,
    StatusId             BIGINT         NOT NULL,
    IsSimulated          BIT            NOT NULL CONSTRAINT DF_Vacancy_IsSimulated DEFAULT 0,
    IsDeleted            BIT            NOT NULL CONSTRAINT DF_Vacancy_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)   NOT NULL CONSTRAINT DF_Vacancy_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT         NOT NULL,
    UpdatedAt            DATETIME2(3)   NULL,
    UpdatedById          BIGINT         NULL,
    RowVersion           ROWVERSION     NOT NULL,
    DeletedAt            DATETIME2(3)   NULL,
    DeletedById          BIGINT         NULL,

    CONSTRAINT PK_Vacancy PRIMARY KEY (Id),
    CONSTRAINT CK_Vacancy_OpenPositions CHECK (OpenPositions > 0),
    CONSTRAINT CK_Vacancy_ClosesOn CHECK (ClosesOn IS NULL OR ClosesOn >= OpenedOn),
    CONSTRAINT FK_Vacancy_DepartmentId FOREIGN KEY (DepartmentId) REFERENCES dbo.Department(Id),
    CONSTRAINT FK_Vacancy_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Vacancy_PositionId FOREIGN KEY (PositionId) REFERENCES dbo.Position(Id),
    CONSTRAINT FK_Vacancy_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Vacancy_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Vacancy_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Vacancy_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Vacancy_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Vacancy_Number
    ON dbo.Vacancy (VacancyNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Vacancy_Department ON dbo.Vacancy (DepartmentId);
CREATE NONCLUSTERED INDEX IX_Vacancy_Factory ON dbo.Vacancy (FactoryId);
CREATE NONCLUSTERED INDEX IX_Vacancy_Position ON dbo.Vacancy (PositionId);
CREATE NONCLUSTERED INDEX IX_Vacancy_StatusDocumentTypeId_StatusId ON dbo.Vacancy (StatusDocumentTypeId, StatusId);
GO
