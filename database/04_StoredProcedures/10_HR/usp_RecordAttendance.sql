-- =============================================================================
-- usp_RecordAttendance
-- Module: 10_HR
-- Inserts a daily dbo.AttendanceRecord for an Employee (computes WorkedMinutes).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RecordAttendance
    @EmployeeId         BIGINT,
    @AttendanceDate     DATE,
    @CheckInAt          DATETIME2(3)    = NULL,
    @CheckOutAt         DATETIME2(3)    = NULL,
    @WorkedMinutes      INT             = NULL,
    @Source             NVARCHAR(20)    = N'Manual',
    @ActorUserId        BIGINT,
    @AttendanceRecordId BIGINT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE Id = @EmployeeId AND IsDeleted = 0 AND IsActive = 1)
        THROW 51801, N'Employee does not exist or is inactive.', 1;

    DECLARE @CalcMinutes INT = @WorkedMinutes;
    IF @CalcMinutes IS NULL AND @CheckInAt IS NOT NULL AND @CheckOutAt IS NOT NULL
        SET @CalcMinutes = DATEDIFF(MINUTE, @CheckInAt, @CheckOutAt);

    IF @CalcMinutes IS NOT NULL AND @CalcMinutes < 0
        THROW 51802, N'WorkedMinutes cannot be negative.', 1;

    INSERT INTO dbo.AttendanceRecord
        (EmployeeId, AttendanceDate, CheckInAt, CheckOutAt, WorkedMinutes, Source, CreatedById)
    VALUES
        (@EmployeeId, @AttendanceDate, @CheckInAt, @CheckOutAt, ISNULL(@CalcMinutes, 0), @Source, @ActorUserId);

    SET @AttendanceRecordId = SCOPE_IDENTITY();
END;
GO
