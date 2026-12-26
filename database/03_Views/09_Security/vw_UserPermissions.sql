SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_UserPermissions
AS
WITH RoleHierarchy AS (
    SELECT
        r.Id AS RootRoleId,
        r.Id AS EffectiveRoleId
    FROM dbo.Role AS r
    WHERE r.IsDeleted = 0
      AND r.IsActive = 1

    UNION ALL

    SELECT
        rh.RootRoleId,
        ri.IncludedRoleId AS EffectiveRoleId
    FROM RoleHierarchy AS rh
    INNER JOIN dbo.RoleInclusion AS ri
        ON ri.RoleId = rh.EffectiveRoleId
       AND ri.IsDeleted = 0
    INNER JOIN dbo.Role AS ir
        ON ir.Id = ri.IncludedRoleId
       AND ir.IsDeleted = 0
       AND ir.IsActive = 1
)
SELECT DISTINCT
    ua.Id                   AS UserAccountId,
    ua.Email,
    ua.DisplayName,
    ufa.FactoryId,
    f.Code                  AS FactoryCode,
    r.Id                    AS AssignedRoleId,
    r.Code                  AS AssignedRoleCode,
    perm.Id                 AS PermissionId,
    perm.Code               AS PermissionCode,
    perm.FunctionArea,
    perm.IsBusinessRecordPermission
FROM dbo.UserFactoryAccess AS ufa
INNER JOIN dbo.UserAccount AS ua
    ON ua.Id = ufa.UserAccountId
   AND ua.IsDeleted = 0
   AND ua.IsActive = 1
INNER JOIN dbo.Factory AS f
    ON f.Id = ufa.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.Role AS r
    ON r.Id = ufa.RoleId
   AND r.IsDeleted = 0
   AND r.IsActive = 1
INNER JOIN RoleHierarchy AS rh
    ON rh.RootRoleId = ufa.RoleId
INNER JOIN dbo.RolePermission AS rp
    ON rp.RoleId = rh.EffectiveRoleId
   AND rp.IsDeleted = 0
INNER JOIN dbo.Permission AS perm
    ON perm.Id = rp.PermissionId
   AND perm.IsDeleted = 0
   AND perm.IsActive = 1
WHERE ufa.IsDeleted = 0;
GO
