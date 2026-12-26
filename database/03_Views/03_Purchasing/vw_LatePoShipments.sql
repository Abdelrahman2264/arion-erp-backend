SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_LatePoShipments
AS
SELECT
    ps.Id                   AS PoShipmentId,
    ps.PurchaseOrderId,
    po.PoNumber,
    po.SupplierId,
    s.LegalName             AS SupplierName,
    po.FactoryId,
    f.Name                  AS FactoryName,
    ps.ShipmentReference,
    ps.ExpectedDate,
    ps.ActualDispatchDate,
    DATEDIFF(DAY, ps.ExpectedDate, CAST(SYSUTCDATETIME() AS DATE)) AS DaysLate,
    st.StatusCode,
    st.StatusName,
    ps.CarrierNote
FROM dbo.PoShipment AS ps
INNER JOIN dbo.PurchaseOrder AS po
    ON po.Id = ps.PurchaseOrderId
   AND po.IsDeleted = 0
   AND po.IsSimulated = 0
INNER JOIN dbo.Supplier AS s
    ON s.Id = po.SupplierId
   AND s.IsDeleted = 0
INNER JOIN dbo.Factory AS f
    ON f.Id = po.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = ps.StatusId
WHERE ps.IsDeleted = 0
  AND ps.IsSimulated = 0
  AND ps.ExpectedDate < CAST(SYSUTCDATETIME() AS DATE)
  AND st.StatusCode NOT IN (N'Delivered', N'Cancelled');
GO
