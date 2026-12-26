SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Employee (
    Id                 BIGINT        NOT NULL IDENTITY(1,1),
    EmployeeNumber     NVARCHAR(30)  NOT NULL,  -- Never reused; comes from NumberSequence
    FullName           NVARCHAR(200) NOT NULL,
    Email              NVARCHAR(256) NULL,
    Phone              NVARCHAR(30)  NULL,
    DepartmentId       BIGINT        NOT NULL,
    FactoryId          BIGINT        NOT NULL,
    PositionId         BIGINT        NOT NULL,
    HireDate           DATE          NOT NULL,
    JobApplicationId   BIGINT        NULL,      -- Application the employee was hired from
    DeactivatedOn      DATE          NULL,
    DeactivationReason NVARCHAR(300) NULL,
    IsActive           BIT           NOT NULL CONSTRAINT DF_Employee_IsActive DEFAULT 1,
    IsSimulated        BIT           NOT NULL CONSTRAINT DF_Employee_IsSimulated DEFAULT 0,
    IsDeleted          BIT           NOT NULL CONSTRAINT DF_Employee_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3)  NOT NULL CONSTRAINT DF_Employee_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT        NOT NULL,
    UpdatedAt          DATETIME2(3)  NULL,
    UpdatedById        BIGINT        NULL,
    RowVersion         ROWVERSION    NOT NULL,
    DeletedAt          DATETIME2(3)  NULL,
    DeletedById        BIGINT        NULL,

    CONSTRAINT PK_Employee PRIMARY KEY (Id),
    CONSTRAINT FK_Employee_DepartmentId FOREIGN KEY (DepartmentId) REFERENCES dbo.Department(Id),
    CONSTRAINT FK_Employee_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_Employee_PositionId FOREIGN KEY (PositionId) REFERENCES dbo.Position(Id),
    CONSTRAINT FK_Employee_JobApplicationId FOREIGN KEY (JobApplicationId) REFERENCES dbo.JobApplication(Id),
    CONSTRAINT FK_Employee_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Employee_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Employee_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Employee_Number
    ON dbo.Employee (EmployeeNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Employee_Department ON dbo.Employee (DepartmentId);
CREATE NONCLUSTERED INDEX IX_Employee_Factory ON dbo.Employee (FactoryId);
CREATE NONCLUSTERED INDEX IX_Employee_Position ON dbo.Employee (PositionId);
CREATE NONCLUSTERED INDEX IX_Employee_JobApplication ON dbo.Employee (JobApplicationId) WHERE JobApplicationId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Employee_FullName ON dbo.Employee (FullName);
CREATE NONCLUSTERED INDEX IX_Employee_Email ON dbo.Employee (Email);
GO
