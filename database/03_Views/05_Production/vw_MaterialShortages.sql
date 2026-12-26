SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_MaterialShortages
AS
WITH StockAgg AS (
    SELECT
        av.ItemId,
        SUM(av.OnHandQuantity)    AS TotalOnHandQty,
        SUM(av.ReservedQuantity)  AS TotalReservedQty,
        SUM(av.AvailableQuantity) AS TotalAvailableQty
    FROM dbo.vw_StockAvailability AS av
    GROUP BY av.ItemId
)
SELECT
    mr.Id                   AS MaterialRequirementId,
    mr.PlanningRunId,
    mr.SalesOrderLineId,
    mr.BomId,
    mr.ComponentItemId,
    i.ItemCode,
    i.Name                  AS ItemName,
    uom.Code                AS UomCode,
    mr.RequiredQuantity,
    mr.AvailableQuantity    AS SnapshotAvailableQty,
    mr.ReservedQuantity     AS SnapshotReservedQty,
    mr.ShortageQuantity     AS PlannedShortageQty,
    ISNULL(sa.TotalAvailableQty, 0) AS CurrentAvailableQty,
    mr.RequiredQuantity - ISNULL(sa.TotalAvailableQty, 0) AS CurrentShortageQty,
    mr.RequiredByDate,
    mr.CoveredAt
FROM dbo.MaterialRequirement AS mr
INNER JOIN dbo.Item AS i
    ON i.Id = mr.ComponentItemId
   AND i.IsDeleted = 0
   AND i.IsSimulated = 0
INNER JOIN dbo.UnitOfMeasure AS uom
    ON uom.Id = mr.UnitOfMeasureId
   AND uom.IsDeleted = 0
LEFT JOIN StockAgg AS sa
    ON sa.ItemId = mr.ComponentItemId
WHERE mr.IsDeleted = 0
  AND mr.CoveredAt IS NULL
  AND (mr.ShortageQuantity > 0 OR mr.RequiredQuantity > ISNULL(sa.TotalAvailableQty, 0));
GO
