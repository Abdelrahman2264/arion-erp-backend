SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_EmployeeDirectory
AS
SELECT
    e.Id                    AS EmployeeId,
    e.EmployeeNumber,
    e.FullName,
    e.Email,
    e.Phone,
    f.Id                    AS FactoryId,
    f.Code                  AS FactoryCode,
    f.Name                  AS FactoryName,
    d.Id                    AS DepartmentId,
    d.Code                  AS DepartmentCode,
    d.Name                  AS DepartmentName,
    p.Id                    AS PositionId,
    p.Code                  AS PositionCode,
    p.Name                  AS PositionName,
    e.HireDate,
    e.DeactivatedOn,
    e.DeactivationReason,
    e.IsActive
FROM dbo.Employee AS e
INNER JOIN dbo.Factory AS f
    ON f.Id = e.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.Department AS d
    ON d.Id = e.DepartmentId
   AND d.IsDeleted = 0
INNER JOIN dbo.Position AS p
    ON p.Id = e.PositionId
   AND p.IsDeleted = 0
WHERE e.IsDeleted = 0
  AND e.IsSimulated = 0;
GO
