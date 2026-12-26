SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_StockValuation
AS
SELECT
    cl.Id                   AS CostLayerId,
    cl.ItemId,
    i.ItemCode,
    i.Name                  AS ItemName,
    cl.StockBatchId,
    b.BatchNumber,
    cl.ReceivedAt,
    cl.OriginalQuantity,
    cl.RemainingQuantity,
    cl.UnitCostBase,
    cl.RemainingQuantity * cl.UnitCostBase AS RemainingValueBase,
    cl.SourceMovementId,
    cl.WarehouseId
FROM dbo.CostLayer AS cl
INNER JOIN dbo.Item AS i
    ON i.Id = cl.ItemId
   AND i.IsDeleted = 0
   AND i.IsSimulated = 0
LEFT JOIN dbo.StockBatch AS b
    ON b.Id = cl.StockBatchId
   AND b.IsDeleted = 0
WHERE cl.RemainingQuantity > 0;
GO
