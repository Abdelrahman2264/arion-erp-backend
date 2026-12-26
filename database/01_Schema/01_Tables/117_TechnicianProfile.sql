SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- One profile per employee
CREATE TABLE dbo.TechnicianProfile (
    Id                 BIGINT       NOT NULL IDENTITY(1,1),
    EmployeeId         BIGINT       NOT NULL,
    AvailabilityStatus NVARCHAR(15) NOT NULL,
    MaxOpenTickets     INT          NULL,  -- Optional workload cap
    IsActive           BIT          NOT NULL CONSTRAINT DF_TechnicianProfile_IsActive DEFAULT 1,
    IsSimulated        BIT          NOT NULL CONSTRAINT DF_TechnicianProfile_IsSimulated DEFAULT 0,
    IsDeleted          BIT          NOT NULL CONSTRAINT DF_TechnicianProfile_IsDeleted DEFAULT 0,
    CreatedAt          DATETIME2(3) NOT NULL CONSTRAINT DF_TechnicianProfile_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById        BIGINT       NOT NULL,
    UpdatedAt          DATETIME2(3) NULL,
    UpdatedById        BIGINT       NULL,
    RowVersion         ROWVERSION   NOT NULL,
    DeletedAt          DATETIME2(3) NULL,
    DeletedById        BIGINT       NULL,

    CONSTRAINT PK_TechnicianProfile PRIMARY KEY (Id),
    CONSTRAINT CK_TechnicianProfile_AvailabilityStatus CHECK (AvailabilityStatus IN ('Available','Busy','OnLeave','Unavailable')),
    CONSTRAINT FK_TechnicianProfile_EmployeeId FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(Id),
    CONSTRAINT FK_TechnicianProfile_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TechnicianProfile_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TechnicianProfile_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Technician_Employee
    ON dbo.TechnicianProfile (EmployeeId)
    WHERE IsDeleted = 0;
GO
