SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_AttendanceMonthly
AS
SELECT
    ar.EmployeeId,
    e.EmployeeNumber,
    e.FullName              AS EmployeeName,
    e.FactoryId,
    DATEFROMPARTS(YEAR(ar.AttendanceDate), MONTH(ar.AttendanceDate), 1) AS AttendanceMonth,
    COUNT(CASE WHEN ar.CheckInAt IS NOT NULL OR ar.WorkedMinutes > 0 THEN 1 END) AS DaysPresent,
    COUNT(CASE WHEN ar.CheckInAt IS NULL AND ISNULL(ar.WorkedMinutes, 0) = 0 THEN 1 END) AS DaysAbsent,
    SUM(ISNULL(ar.WorkedMinutes, 0)) AS TotalWorkedMinutes
FROM dbo.AttendanceRecord AS ar
INNER JOIN dbo.Employee AS e
    ON e.Id = ar.EmployeeId
   AND e.IsDeleted = 0
   AND e.IsSimulated = 0
WHERE ar.IsDeleted = 0
GROUP BY
    ar.EmployeeId, e.EmployeeNumber, e.FullName, e.FactoryId,
    YEAR(ar.AttendanceDate), MONTH(ar.AttendanceDate);
GO
