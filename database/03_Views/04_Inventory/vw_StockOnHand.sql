SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_StockOnHand
AS
SELECT
    sb.Id                   AS StockBalanceId,
    sb.ItemId,
    i.ItemCode,
    i.Name                  AS ItemName,
    uom.Code                AS UomCode,
    sb.WarehouseId,
    w.Code                  AS WarehouseCode,
    w.Name                  AS WarehouseName,
    w.FactoryId,
    sb.StorageLocationId,
    sl.Code                 AS StorageLocationCode,
    sb.StockBatchId,
    b.BatchNumber,
    ss.Id                   AS StockStatusId,
    ss.Code                 AS StockStatusCode,
    ss.Name                 AS StockStatusName,
    ss.IsAvailableForPlanning,
    ss.IsPhysicalStock,
    sb.Quantity
FROM dbo.StockBalance AS sb
INNER JOIN dbo.Item AS i
    ON i.Id = sb.ItemId
   AND i.IsDeleted = 0
   AND i.IsSimulated = 0
INNER JOIN dbo.UnitOfMeasure AS uom
    ON uom.Id = i.UnitOfMeasureId
   AND uom.IsDeleted = 0
INNER JOIN dbo.Warehouse AS w
    ON w.Id = sb.WarehouseId
   AND w.IsDeleted = 0
   AND w.IsSimulated = 0
LEFT JOIN dbo.StorageLocation AS sl
    ON sl.Id = sb.StorageLocationId
   AND sl.IsDeleted = 0
LEFT JOIN dbo.StockBatch AS b
    ON b.Id = sb.StockBatchId
   AND b.IsDeleted = 0
INNER JOIN dbo.StockStatus AS ss
    ON ss.Id = sb.StockStatusId
   AND ss.IsDeleted = 0;
GO
