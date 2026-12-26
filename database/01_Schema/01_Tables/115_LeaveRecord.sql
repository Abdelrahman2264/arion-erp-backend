SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.LeaveRecord (
    Id           BIGINT        NOT NULL IDENTITY(1,1),
    EmployeeId   BIGINT        NOT NULL,
    LeaveTypeId  BIGINT        NOT NULL,  -- Leave type; unpaid is the only one in the requirements
    StartDate    DATE          NOT NULL,
    EndDate      DATE          NOT NULL,
    Days         DECIMAL(5,2)  NOT NULL,
    PayrollMonth DATE          NOT NULL,  -- First day of the month the deduction applies to
    Notes        NVARCHAR(300) NULL,
    IsDeleted    BIT           NOT NULL CONSTRAINT DF_LeaveRecord_IsDeleted DEFAULT 0,
    CreatedAt    DATETIME2(3)  NOT NULL CONSTRAINT DF_LeaveRecord_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById  BIGINT        NOT NULL,
    UpdatedAt    DATETIME2(3)  NULL,
    UpdatedById  BIGINT        NULL,
    RowVersion   ROWVERSION    NOT NULL,
    DeletedAt    DATETIME2(3)  NULL,
    DeletedById  BIGINT        NULL,

    CONSTRAINT PK_LeaveRecord PRIMARY KEY (Id),
    CONSTRAINT CK_LeaveRecord_EndDate CHECK (EndDate >= StartDate),
    CONSTRAINT CK_LeaveRecord_Days CHECK (Days > 0),
    CONSTRAINT FK_LeaveRecord_EmployeeId FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(Id),
    CONSTRAINT FK_LeaveRecord_LeaveTypeId FOREIGN KEY (LeaveTypeId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_LeaveRecord_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_LeaveRecord_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_LeaveRecord_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_LeaveRecord_EmployeeId_StartDate ON dbo.LeaveRecord (EmployeeId, StartDate);
CREATE NONCLUSTERED INDEX IX_LeaveRecord_LeaveType ON dbo.LeaveRecord (LeaveTypeId);
GO
