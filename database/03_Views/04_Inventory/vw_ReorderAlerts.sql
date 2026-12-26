SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_ReorderAlerts
AS
SELECT
    p.Id                    AS StockLevelPolicyId,
    p.ItemId,
    i.ItemCode,
    i.Name                  AS ItemName,
    p.WarehouseId,
    w.Code                  AS WarehouseCode,
    w.Name                  AS WarehouseName,
    p.ReorderLevel,
    p.ReorderQuantity,
    ISNULL(av.OnHandQuantity, 0)    AS OnHandQuantity,
    ISNULL(av.ReservedQuantity, 0)  AS ReservedQuantity,
    ISNULL(av.AvailableQuantity, 0) AS AvailableQuantity,
    p.ReorderLevel - ISNULL(av.AvailableQuantity, 0) AS DeficitQuantity
FROM dbo.StockLevelPolicy AS p
INNER JOIN dbo.Item AS i
    ON i.Id = p.ItemId
   AND i.IsDeleted = 0
   AND i.IsSimulated = 0
INNER JOIN dbo.Warehouse AS w
    ON w.Id = p.WarehouseId
   AND w.IsDeleted = 0
   AND w.IsSimulated = 0
LEFT JOIN dbo.vw_StockAvailability AS av
    ON av.ItemId = p.ItemId
   AND av.WarehouseId = p.WarehouseId
WHERE p.IsDeleted = 0
  AND p.IsActive = 1
  AND ISNULL(av.AvailableQuantity, 0) <= p.ReorderLevel;
GO
