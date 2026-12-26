SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_UnitTraceability
AS
SELECT
    u.Id                    AS UnitId,
    u.SerialNumber,
    u.ReworkCount,
    ust.StatusName          AS UnitStatusName,
    ss.Name                 AS StockStatusName,
    i.ItemCode,
    i.Name                  AS ProductName,
    pl.Code                 AS ProductLineCode,
    pb.Id                   AS ProductionBatchId,
    pb.BatchNumber,
    po.Id                   AS ProductionOrderId,
    po.ProductionOrderNumber,
    po.ActualEndAt          AS ProducedAt,
    ie.Id                   AS InstalledEquipmentId,
    ie.CustomerCompanyId,
    cc.LegalName            AS CustomerName,
    d.Id                    AS DeliveryOrderId,
    d.DeliveryNumber,
    d.DeliveredAt,
    ie.WarrantyStartDate,
    ie.WarrantyEndDate,
    ie.IsActive             AS IsCurrentlyInstalled
FROM dbo.Unit AS u
INNER JOIN dbo.ProductModel AS pm
    ON pm.Id = u.ProductModelId
   AND pm.IsDeleted = 0
INNER JOIN dbo.Item AS i
    ON i.Id = pm.ItemId
   AND i.IsDeleted = 0
INNER JOIN dbo.ProductLine AS pl
    ON pl.Id = pm.ProductLineId
   AND pl.IsDeleted = 0
INNER JOIN dbo.ProductionBatch AS pb
    ON pb.Id = u.ProductionBatchId
   AND pb.IsDeleted = 0
   AND pb.IsSimulated = 0
INNER JOIN dbo.ProductionOrder AS po
    ON po.Id = pb.ProductionOrderId
   AND po.IsDeleted = 0
   AND po.IsSimulated = 0
INNER JOIN dbo.vw_StatusLookup AS ust
    ON ust.StatusId = u.StatusId
INNER JOIN dbo.StockStatus AS ss
    ON ss.Id = u.StockStatusId
   AND ss.IsDeleted = 0
LEFT JOIN dbo.InstalledEquipment AS ie
    ON ie.UnitId = u.Id
   AND ie.IsDeleted = 0
   AND ie.IsSimulated = 0
LEFT JOIN dbo.CustomerCompany AS cc
    ON cc.Id = ie.CustomerCompanyId
   AND cc.IsDeleted = 0
LEFT JOIN dbo.DeliveryOrder AS d
    ON d.Id = ie.DeliveryOrderId
   AND d.IsDeleted = 0
   AND d.IsSimulated = 0
WHERE u.IsDeleted = 0;
GO
