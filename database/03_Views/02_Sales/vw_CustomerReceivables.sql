SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_CustomerReceivables
AS
SELECT
    si.Id                   AS SalesInvoiceId,
    si.InvoiceNumber,
    si.DocumentKind,
    si.CustomerCompanyId,
    c.CustomerNumber,
    c.LegalName             AS CustomerName,
    si.FactoryId,
    f.Name                  AS FactoryName,
    si.InvoiceDate,
    si.DueDate,
    DATEDIFF(DAY, si.DueDate, CAST(SYSUTCDATETIME() AS DATE)) AS DaysPastDue,
    cur.Code                AS CurrencyCode,
    si.TotalAmount,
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
FROM dbo.SalesInvoice AS si
INNER JOIN dbo.CustomerCompany AS c
    ON c.Id = si.CustomerCompanyId
   AND c.IsDeleted = 0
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
