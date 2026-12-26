SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- SECURITY: Salary data MUST be restricted to Payroll Officer and HR Manager roles only.
-- Example:
--   REVOKE SELECT ON dbo.vw_CurrentSalary FROM PUBLIC;
--   GRANT  SELECT ON dbo.vw_CurrentSalary TO [Role_PayrollOfficer], [Role_HrManager];
CREATE OR ALTER VIEW dbo.vw_CurrentSalary
AS
SELECT
    ss.Id                   AS SalaryStructureId,
    e.Id                    AS EmployeeId,
    e.EmployeeNumber,
    e.FullName              AS EmployeeName,
    ss.EffectiveFrom,
    ss.EffectiveTo,
    ss.BasicSalary,
    ss.ChangeReason,
    ss.ApprovedAt,
    pct.Code                AS ComponentCode,
    pct.Name                AS ComponentName,
    pct.Category            AS ComponentCategory,
    pct.IsTaxable,
    sc.Amount               AS ComponentAmount,
    sc.Percentage           AS ComponentPercentage
FROM dbo.SalaryStructure AS ss
INNER JOIN dbo.Employee AS e
    ON e.Id = ss.EmployeeId
   AND e.IsDeleted = 0
   AND e.IsSimulated = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = ss.StatusId
   AND st.StatusCode = N'Approved'
LEFT JOIN dbo.SalaryComponent AS sc
    ON sc.SalaryStructureId = ss.Id
   AND sc.IsDeleted = 0
LEFT JOIN dbo.PayComponentType AS pct
    ON pct.Id = sc.PayComponentTypeId
   AND pct.IsDeleted = 0
WHERE ss.IsDeleted = 0
  AND ss.IsSimulated = 0
  AND ss.EffectiveFrom <= CAST(SYSUTCDATETIME() AS DATE)
  AND (ss.EffectiveTo IS NULL OR ss.EffectiveTo >= CAST(SYSUTCDATETIME() AS DATE));
GO
