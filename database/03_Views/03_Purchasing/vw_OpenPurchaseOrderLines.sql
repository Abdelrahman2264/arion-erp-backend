SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_OpenPurchaseOrderLines
AS
SELECT
    pol.Id                  AS PurchaseOrderLineId,
    po.Id                   AS PurchaseOrderId,
    po.PoNumber,
    po.SupplierId,
    s.LegalName             AS SupplierName,
    po.FactoryId,
    f.Name                  AS FactoryName,
    pol.ItemId,
    i.ItemCode,
    i.Name                  AS ItemName,
    uom.Code                AS UomCode,
    pol.Quantity            AS OrderedQuantity,
    pol.ReceivedQuantity,
    pol.Quantity - pol.ReceivedQuantity AS OpenQuantity,
    pol.UnitPrice,
    pol.ExpectedDeliveryDate,
    st.StatusName           AS PoStatusName
FROM dbo.PurchaseOrderLine AS pol
INNER JOIN dbo.PurchaseOrder AS po
    ON po.Id = pol.PurchaseOrderId
   AND po.IsDeleted = 0
   AND po.IsSimulated = 0
INNER JOIN dbo.Supplier AS s
    ON s.Id = po.SupplierId
   AND s.IsDeleted = 0
INNER JOIN dbo.Factory AS f
    ON f.Id = po.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.Item AS i
    ON i.Id = pol.ItemId
   AND i.IsDeleted = 0
INNER JOIN dbo.UnitOfMeasure AS uom
    ON uom.Id = pol.UnitOfMeasureId
   AND uom.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = po.StatusId
WHERE pol.IsDeleted = 0
  AND pol.Quantity > pol.ReceivedQuantity
  AND st.StatusCode NOT IN (N'Cancelled', N'Closed');
GO
