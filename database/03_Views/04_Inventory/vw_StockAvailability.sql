SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_StockAvailability
AS
WITH OnHand AS (
    SELECT
        sb.ItemId,
        sb.WarehouseId,
        SUM(sb.Quantity) AS OnHandQuantity
    FROM dbo.StockBalance AS sb
    INNER JOIN dbo.StockStatus AS ss
        ON ss.Id = sb.StockStatusId
       AND ss.IsDeleted = 0
       AND ss.IsAvailableForPlanning = 1
    GROUP BY sb.ItemId, sb.WarehouseId
),
Reserved AS (
    SELECT
        r.ItemId,
        r.WarehouseId,
        SUM(r.Quantity) AS ReservedQuantity
    FROM dbo.Reservation AS r
    INNER JOIN dbo.vw_StatusLookup AS st
        ON st.StatusId = r.StatusId
       AND st.StatusCode = N'Active'
    WHERE r.IsDeleted = 0
    GROUP BY r.ItemId, r.WarehouseId
)
SELECT
    i.Id                    AS ItemId,
    i.ItemCode,
    i.Name                  AS ItemName,
    w.Id                    AS WarehouseId,
    w.Code                  AS WarehouseCode,
    w.Name                  AS WarehouseName,
    ISNULL(oh.OnHandQuantity, 0)                                     AS OnHandQuantity,
    ISNULL(rv.ReservedQuantity, 0)                                   AS ReservedQuantity,
    ISNULL(oh.OnHandQuantity, 0) - ISNULL(rv.ReservedQuantity, 0)    AS AvailableQuantity
FROM OnHand AS oh
FULL OUTER JOIN Reserved AS rv
    ON rv.ItemId = oh.ItemId
   AND rv.WarehouseId = oh.WarehouseId
INNER JOIN dbo.Item AS i
    ON i.Id = COALESCE(oh.ItemId, rv.ItemId)
   AND i.IsDeleted = 0
   AND i.IsSimulated = 0
INNER JOIN dbo.Warehouse AS w
    ON w.Id = COALESCE(oh.WarehouseId, rv.WarehouseId)
   AND w.IsDeleted = 0
   AND w.IsSimulated = 0;
GO
