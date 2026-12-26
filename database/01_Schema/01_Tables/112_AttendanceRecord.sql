SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.AttendanceRecord (
    Id             BIGINT       NOT NULL IDENTITY(1,1),
    EmployeeId     BIGINT       NOT NULL,
    AttendanceDate DATE         NOT NULL,
    CheckInAt      DATETIME2(3) NULL,
    CheckOutAt     DATETIME2(3) NULL,
    WorkedMinutes  AS (DATEDIFF(MINUTE, CheckInAt, CheckOutAt)) PERSISTED,  -- NULL when either time is missing
    Source         NVARCHAR(10) NOT NULL,
    IsDeleted      BIT          NOT NULL CONSTRAINT DF_AttendanceRecord_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3) NOT NULL CONSTRAINT DF_AttendanceRecord_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT       NOT NULL,
    UpdatedAt      DATETIME2(3) NULL,
    UpdatedById    BIGINT       NULL,
    RowVersion     ROWVERSION   NOT NULL,
    DeletedAt      DATETIME2(3) NULL,
    DeletedById    BIGINT       NULL,

    CONSTRAINT PK_AttendanceRecord PRIMARY KEY (Id),
    CONSTRAINT CK_AttendanceRecord_CheckOutAt CHECK (CheckOutAt IS NULL OR CheckInAt IS NULL OR CheckOutAt > CheckInAt),
    CONSTRAINT CK_AttendanceRecord_Source CHECK (Source IN ('Manual','Simulated','Import')),
    CONSTRAINT FK_AttendanceRecord_EmployeeId FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(Id),
    CONSTRAINT FK_AttendanceRecord_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AttendanceRecord_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_AttendanceRecord_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Attendance
    ON dbo.AttendanceRecord (EmployeeId, AttendanceDate)
    WHERE IsDeleted = 0;
GO
