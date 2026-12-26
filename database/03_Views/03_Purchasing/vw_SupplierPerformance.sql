SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_SupplierPerformance
AS
WITH LatestScore AS (
    SELECT
        ss.*,
        ROW_NUMBER() OVER (PARTITION BY ss.SupplierId ORDER BY ss.PeriodEnd DESC, ss.CalculatedAt DESC) AS rn
    FROM dbo.SupplierScore AS ss
    WHERE ss.IsDeleted = 0
),
DelayAgg AS (
    SELECT
        po.SupplierId,
        COUNT(sdr.Id) AS DelayCount
    FROM dbo.SupplierDelayRecord AS sdr
    INNER JOIN dbo.PoShipment AS ps
        ON ps.Id = sdr.PoShipmentId
       AND ps.IsDeleted = 0
       AND ps.IsSimulated = 0
    INNER JOIN dbo.PurchaseOrder AS po
        ON po.Id = ps.PurchaseOrderId
       AND po.IsDeleted = 0
       AND po.IsSimulated = 0
    WHERE sdr.IsDeleted = 0
    GROUP BY po.SupplierId
)
SELECT
    s.Id                    AS SupplierId,
    s.SupplierNumber,
    s.LegalName             AS SupplierName,
    s.DefaultLeadTimeDays,
    ls.PeriodStart,
    ls.PeriodEnd,
    ls.OnTimeDeliveryRatePercent,
    ls.QualityPassRatePercent,
    ls.ReceiptsCount,
    ls.HighRiskLotCount,
    ls.CompositeScore,
    ls.CalculatedAt,
    ISNULL(da.DelayCount, 0) AS DelayCount
FROM dbo.Supplier AS s
LEFT JOIN LatestScore AS ls
    ON ls.SupplierId = s.Id
   AND ls.rn = 1
LEFT JOIN DelayAgg AS da
    ON da.SupplierId = s.Id
WHERE s.IsDeleted = 0
  AND s.IsSimulated = 0;
GO
