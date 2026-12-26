SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_UserDirectory
AS
SELECT
    ua.Id               AS UserAccountId,
    ua.Email,
    ua.DisplayName,
    ua.AccountType,
    ua.IsActive         AS UserIsActive,
    ua.IsLocked,
    ua.LastLoginAt,
    ua.IsSimulated,
    e.Id                AS EmployeeId,
    e.EmployeeNumber,
    e.FullName          AS EmployeeFullName,
    cc.Id               AS CustomerContactId,
    cc.FullName         AS ContactFullName,
    cc.CustomerCompanyId,
    f.Id                AS FactoryId,
    f.Code              AS FactoryCode,
    f.Name              AS FactoryName,
    ufa.IsDefault       AS IsDefaultFactory,
    r.Id                AS RoleId,
    r.Code              AS RoleCode,
    r.Name              AS RoleName,
    r.IsManagerRole
FROM dbo.UserAccount AS ua
LEFT JOIN dbo.Employee AS e
    ON e.Id = ua.EmployeeId
   AND e.IsDeleted = 0
LEFT JOIN dbo.CustomerContact AS cc
    ON cc.Id = ua.CustomerContactId
   AND cc.IsDeleted = 0
LEFT JOIN dbo.UserFactoryAccess AS ufa
    ON ufa.UserAccountId = ua.Id
   AND ufa.IsDeleted = 0
LEFT JOIN dbo.Factory AS f
    ON f.Id = ufa.FactoryId
   AND f.IsDeleted = 0
LEFT JOIN dbo.Role AS r
    ON r.Id = ufa.RoleId
   AND r.IsDeleted = 0
WHERE ua.IsDeleted = 0;
GO
