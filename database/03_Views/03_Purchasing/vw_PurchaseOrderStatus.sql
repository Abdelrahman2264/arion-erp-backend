SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_PurchaseOrderStatus
AS
WITH LineAgg AS (
    SELECT
        pol.PurchaseOrderId,
        SUM(pol.Quantity)         AS TotalOrderedQty,
        SUM(pol.ReceivedQuantity) AS TotalReceivedQty,
        SUM(pol.InvoicedQuantity) AS TotalInvoicedQty
    FROM dbo.PurchaseOrderLine AS pol
    WHERE pol.IsDeleted = 0
    GROUP BY pol.PurchaseOrderId
)
SELECT
    po.Id                   AS PurchaseOrderId,
    po.PoNumber,
    po.OrderDate,
    po.ExpectedDeliveryDate,
    po.SupplierId,
    s.SupplierNumber,
    s.LegalName             AS SupplierName,
    po.PurchaseRequisitionId,
    pr.RequisitionNumber,
    po.FactoryId,
    f.Name                  AS FactoryName,
    po.WarehouseId,
    w.Name                  AS WarehouseName,
    st.StatusCode,
    st.StatusName,
    cur.Code                AS CurrencyCode,
    po.TotalAmount,
    po.TotalAmountBase,
    ISNULL(la.TotalOrderedQty, 0)  AS TotalOrderedQty,
    ISNULL(la.TotalReceivedQty, 0) AS TotalReceivedQty,
    ISNULL(la.TotalInvoicedQty, 0) AS TotalInvoicedQty,
    CAST(CASE WHEN ISNULL(la.TotalOrderedQty, 0) = 0 THEN 0
              ELSE (la.TotalReceivedQty * 100.0) / la.TotalOrderedQty END AS DECIMAL(5,2)) AS ReceivedPercent,
    CAST(CASE WHEN ISNULL(la.TotalOrderedQty, 0) = 0 THEN 0
              ELSE (la.TotalInvoicedQty * 100.0) / la.TotalOrderedQty END AS DECIMAL(5,2)) AS InvoicedPercent
FROM dbo.PurchaseOrder AS po
INNER JOIN dbo.Supplier AS s
    ON s.Id = po.SupplierId
   AND s.IsDeleted = 0
INNER JOIN dbo.Factory AS f
    ON f.Id = po.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.Warehouse AS w
    ON w.Id = po.WarehouseId
   AND w.IsDeleted = 0
INNER JOIN dbo.Currency AS cur
    ON cur.Id = po.CurrencyId
   AND cur.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = po.StatusId
LEFT JOIN dbo.PurchaseRequisition AS pr
    ON pr.Id = po.PurchaseRequisitionId
   AND pr.IsDeleted = 0
LEFT JOIN LineAgg AS la
    ON la.PurchaseOrderId = po.Id
WHERE po.IsDeleted = 0
  AND po.IsSimulated = 0;
GO
