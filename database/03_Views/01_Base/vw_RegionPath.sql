SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_RegionPath
AS
WITH RegionCte AS (
    SELECT
        r.Id                AS RegionId,
        r.ParentRegionId,
        r.Code,
        r.Name,
        r.RegionType,
        r.IsActive,
        0                   AS RegionLevel,
        CAST(r.Name AS NVARCHAR(1000)) AS FullPath
    FROM dbo.Region AS r
    WHERE r.ParentRegionId IS NULL
      AND r.IsDeleted = 0

    UNION ALL

    SELECT
        c.Id                AS RegionId,
        c.ParentRegionId,
        c.Code,
        c.Name,
        c.RegionType,
        c.IsActive,
        p.RegionLevel + 1   AS RegionLevel,
        CAST(p.FullPath + N' > ' + c.Name AS NVARCHAR(1000)) AS FullPath
    FROM dbo.Region AS c
    INNER JOIN RegionCte AS p
        ON p.RegionId = c.ParentRegionId
    WHERE c.IsDeleted = 0
)
SELECT
    RegionId,
    ParentRegionId,
    Code,
    Name,
    RegionType,
    RegionLevel,
    FullPath,
    IsActive
FROM RegionCte;
GO
