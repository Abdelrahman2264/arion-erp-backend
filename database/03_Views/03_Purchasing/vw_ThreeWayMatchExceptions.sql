SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_ThreeWayMatchExceptions
AS
SELECT
    tm.Id                   AS ThreeWayMatchResultId,
    tm.SupplierInvoiceId,
    si.SupplierInvoiceNumber,
    s.LegalName             AS SupplierName,
    tm.SupplierInvoiceLineId,
    tm.PurchaseOrderLineId,
    po.PoNumber,
    tm.GoodsReceiptLineId,
    tm.OrderedQuantity,
    tm.ReceivedQuantity,
    tm.InvoicedQuantity,
    tm.QuantityVariance,
    tm.OrderedUnitPrice,
    tm.InvoicedUnitPrice,
    tm.PriceVariance,
    tm.Result,
    tm.MatchedAt
FROM dbo.ThreeWayMatchResult AS tm
INNER JOIN dbo.SupplierInvoice AS si
    ON si.Id = tm.SupplierInvoiceId
   AND si.IsDeleted = 0
   AND si.IsSimulated = 0
INNER JOIN dbo.Supplier AS s
    ON s.Id = si.SupplierId
   AND s.IsDeleted = 0
LEFT JOIN dbo.PurchaseOrderLine AS pol
    ON pol.Id = tm.PurchaseOrderLineId
   AND pol.IsDeleted = 0
LEFT JOIN dbo.PurchaseOrder AS po
    ON po.Id = pol.PurchaseOrderId
   AND po.IsDeleted = 0
WHERE tm.Result = N'Mismatch';
GO
