SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_SalesOrderLineDetail
AS
WITH DeliveredQty AS (
    SELECT
        ie.SalesOrderLineId,
        COUNT(*) AS DeliveredQuantity
    FROM dbo.InstalledEquipment AS ie
    WHERE ie.IsDeleted = 0
      AND ie.IsSimulated = 0
      AND ie.SalesOrderLineId IS NOT NULL
    GROUP BY ie.SalesOrderLineId
),
InvoicedQty AS (
    SELECT
        sil.SalesOrderLineId,
        SUM(CASE WHEN si.DocumentKind = N'CreditNote' THEN -sil.Quantity ELSE sil.Quantity END) AS InvoicedQuantity
    FROM dbo.SalesInvoiceLine AS sil
    INNER JOIN dbo.SalesInvoice AS si
        ON si.Id = sil.SalesInvoiceId
       AND si.IsDeleted = 0
       AND si.IsSimulated = 0
    WHERE sil.IsDeleted = 0
      AND sil.SalesOrderLineId IS NOT NULL
    GROUP BY sil.SalesOrderLineId
)
SELECT
    sol.Id                  AS SalesOrderLineId,
    so.Id                   AS SalesOrderId,
    so.OrderNumber,
    so.OrderDate,
    sol.ProductModelId,
    i.ItemCode,
    i.Name                  AS ProductName,
    pl.Code                 AS ProductLineCode,
    pl.Name                 AS ProductLineName,
    pm.SizeDescription,
    sol.Quantity            AS OrderedQuantity,
    CAST(ISNULL(dq.DeliveredQuantity, 0) AS DECIMAL(18,4)) AS DeliveredQuantity,
    CAST(ISNULL(iq.InvoicedQuantity, 0) AS DECIMAL(18,4))  AS InvoicedQuantity,
    sol.UnitPrice,
    sol.DiscountPercent,
    sol.LineNetAmount,
    sol.TaxRatePercent,
    sol.TaxAmount,
    sol.LineTotal,
    sol.RequestedDeliveryDate
FROM dbo.SalesOrderLine AS sol
INNER JOIN dbo.SalesOrder AS so
    ON so.Id = sol.SalesOrderId
   AND so.IsDeleted = 0
   AND so.IsSimulated = 0
INNER JOIN dbo.ProductModel AS pm
    ON pm.Id = sol.ProductModelId
   AND pm.IsDeleted = 0
INNER JOIN dbo.Item AS i
    ON i.Id = pm.ItemId
   AND i.IsDeleted = 0
INNER JOIN dbo.ProductLine AS pl
    ON pl.Id = pm.ProductLineId
   AND pl.IsDeleted = 0
LEFT JOIN DeliveredQty AS dq
    ON dq.SalesOrderLineId = sol.Id
LEFT JOIN InvoicedQty AS iq
    ON iq.SalesOrderLineId = sol.Id
WHERE sol.IsDeleted = 0;
GO
