SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_SalesOrderHeader
AS
SELECT
    so.Id                   AS SalesOrderId,
    so.OrderNumber,
    so.OrderType,
    so.OrderDate,
    so.RequestedDeliveryDate,
    so.PromisedDeliveryDate,
    so.ConfirmedAt,
    so.CancelledAt,
    so.CustomerCompanyId,
    cc.CustomerNumber,
    cc.LegalName            AS CustomerName,
    so.SalesRepId,
    rep.DisplayName         AS SalesRepName,
    so.OwningFactoryId,
    ofac.Code               AS OwningFactoryCode,
    ofac.Name               AS OwningFactoryName,
    so.ProductionFactoryId,
    pfac.Code               AS ProductionFactoryCode,
    pfac.Name               AS ProductionFactoryName,
    st.StatusCode,
    st.StatusName,
    st.IsTerminal           AS IsTerminalStatus,
    cur.Code                AS CurrencyCode,
    so.ExchangeRate,
    so.PricesIncludeTax,
    so.SubtotalAmount,
    so.DiscountAmount,
    so.TaxAmount,
    so.TotalAmount,
    so.TotalAmountBase,
    pt.Name                 AS PaymentTermName,
    so.HoldReason,
    cr.Name                 AS CancelReasonName,
    so.Notes
FROM dbo.SalesOrder AS so
INNER JOIN dbo.CustomerCompany AS cc
    ON cc.Id = so.CustomerCompanyId
   AND cc.IsDeleted = 0
INNER JOIN dbo.UserAccount AS rep
    ON rep.Id = so.SalesRepId
   AND rep.IsDeleted = 0
INNER JOIN dbo.Factory AS ofac
    ON ofac.Id = so.OwningFactoryId
   AND ofac.IsDeleted = 0
INNER JOIN dbo.Factory AS pfac
    ON pfac.Id = so.ProductionFactoryId
   AND pfac.IsDeleted = 0
INNER JOIN dbo.Currency AS cur
    ON cur.Id = so.CurrencyId
   AND cur.IsDeleted = 0
INNER JOIN dbo.PaymentTerm AS pt
    ON pt.Id = so.PaymentTermId
   AND pt.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = so.StatusId
LEFT JOIN dbo.CodeValue AS cr
    ON cr.Id = so.CancelReasonId
   AND cr.IsDeleted = 0
WHERE so.IsDeleted = 0
  AND so.IsSimulated = 0;
GO
