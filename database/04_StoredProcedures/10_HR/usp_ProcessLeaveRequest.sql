-- =============================================================================
-- usp_ProcessLeaveRequest
-- Module: 10_HR
-- Records a validated leave entry into dbo.LeaveRecord.
-- NOTE (Schema Gap): dbo.LeaveRecord has no approval/status columns; approval
-- orchestration must be handled via dbo.ApprovalRequest in the application layer.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ProcessLeaveRequest
    @EmployeeId     BIGINT,
    @LeaveTypeId    BIGINT,
    @StartDate      DATE,
    @EndDate        DATE,
    @Days           DECIMAL(5,2),
    @PayrollMonth   DATE,
    @Notes          NVARCHAR(500) = NULL,
    @ActorUserId    BIGINT,
    @LeaveRecordId  BIGINT        OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @EndDate < @StartDate
        THROW 51811, N'EndDate cannot precede StartDate.', 1;

    IF @Days IS NULL OR @Days <= 0
        THROW 51812, N'Days must be greater than zero.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE Id = @EmployeeId AND IsDeleted = 0 AND IsActive = 1)
        THROW 51813, N'Employee does not exist or is inactive.', 1;

    IF EXISTS (
        SELECT 1 FROM dbo.LeaveRecord
        WHERE EmployeeId = @EmployeeId
          AND IsDeleted = 0
          AND StartDate <= @EndDate
          AND EndDate >= @StartDate
    )
        THROW 51814, N'Overlapping LeaveRecord already exists for this employee.', 1;

    INSERT INTO dbo.LeaveRecord
        (EmployeeId, LeaveTypeId, StartDate, EndDate, Days, PayrollMonth, Notes, CreatedById)
    VALUES
        (@EmployeeId, @LeaveTypeId, @StartDate, @EndDate, @Days, @PayrollMonth, @Notes, @ActorUserId);

    SET @LeaveRecordId = SCOPE_IDENTITY();
END;
GO
