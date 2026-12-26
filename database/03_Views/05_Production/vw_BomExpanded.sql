SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_BomExpanded
AS
SELECT
    b.Id                    AS BomId,
    b.VersionNo,
    b.EffectiveFrom,
    b.ProductModelId,
    pi.ItemCode             AS ParentItemCode,
    pi.Name                 AS ParentItemName,
    bl.Id                   AS BomLineId,
    bl.ComponentItemId,
    ci.ItemCode             AS ComponentItemCode,
    ci.Name                 AS ComponentItemName,
    bl.QuantityPerUnit,
    uom.Code                AS UomCode,
    uom.Name                AS UomName
FROM dbo.Bom AS b
INNER JOIN dbo.BomLine AS bl
    ON bl.BomId = b.Id
   AND bl.IsDeleted = 0
INNER JOIN dbo.ProductModel AS pm
    ON pm.Id = b.ProductModelId
   AND pm.IsDeleted = 0
INNER JOIN dbo.Item AS pi
    ON pi.Id = pm.ItemId
   AND pi.IsDeleted = 0
INNER JOIN dbo.Item AS ci
    ON ci.Id = bl.ComponentItemId
   AND ci.IsDeleted = 0
INNER JOIN dbo.UnitOfMeasure AS uom
    ON uom.Id = bl.UnitOfMeasureId
   AND uom.IsDeleted = 0
WHERE b.IsDeleted = 0
  AND b.IsSimulated = 0
  AND b.IsActive = 1;
GO
