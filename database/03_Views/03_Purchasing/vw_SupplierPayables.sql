SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_SupplierPayables
AS
SELECT
    si.Id                   AS SupplierInvoiceId,
    si.SupplierInvoiceNumber,
    si.SupplierReference,
    si.DocumentKind,
    si.SupplierId,
    s.SupplierNumber,
    s.LegalName             AS SupplierName,
    si.FactoryId,
    f.Name                  AS FactoryName,
    si.InvoiceDate,
    si.DueDate,
    DATEDIFF(DAY, si.DueDate, CAST(SYSUTCDATETIME() AS DATE)) AS DaysPastDue,
    cur.Code                AS CurrencyCode,
    si.TotalAmount,
    si.WithholdingAmount,
    si.OutstandingAmount,
    si.OutstandingAmount * si.ExchangeRate AS OutstandingAmountBase,
    CASE
        WHEN DATEDIFF(DAY, si.DueDate, CAST(SYSUTCDATETIME() AS DATE)) <= 0 THEN N'Current'
        WHEN DATEDIFF(DAY, si.DueDate, CAST(SYSUTCDATETIME() AS DATE)) BETWEEN 1 AND 30 THEN N'1-30 Days'
        WHEN DATEDIFF(DAY, si.DueDate, CAST(SYSUTCDATETIME() AS DATE)) BETWEEN 31 AND 60 THEN N'31-60 Days'
        WHEN DATEDIFF(DAY, si.DueDate, CAST(SYSUTCDATETIME() AS DATE)) BETWEEN 61 AND 90 THEN N'61-90 Days'
        ELSE N'90+ Days'
    END                     AS AgingBucket,
    st.StatusCode,
    st.StatusName
FROM dbo.SupplierInvoice AS si
INNER JOIN dbo.Supplier AS s
    ON s.Id = si.SupplierId
   AND s.IsDeleted = 0
INNER JOIN dbo.Factory AS f
    ON f.Id = si.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.Currency AS cur
    ON cur.Id = si.CurrencyId
   AND cur.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = si.StatusId
WHERE si.IsDeleted = 0
  AND si.IsSimulated = 0
  AND si.OutstandingAmount <> 0;
GO
