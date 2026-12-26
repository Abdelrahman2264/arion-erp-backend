SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_CustomerOverview
AS
WITH Outstanding AS (
    SELECT
        si.CustomerCompanyId,
        SUM(si.OutstandingAmount * si.ExchangeRate) AS OutstandingBalanceBase
    FROM dbo.SalesInvoice AS si
    WHERE si.IsDeleted = 0
      AND si.IsSimulated = 0
      AND si.OutstandingAmount > 0
    GROUP BY si.CustomerCompanyId
),
PrimaryContact AS (
    SELECT
        cc.CustomerCompanyId,
        cc.FullName,
        cc.Email,
        cc.Phone,
        ROW_NUMBER() OVER (PARTITION BY cc.CustomerCompanyId ORDER BY cc.IsPrimary DESC, cc.Id ASC) AS rn
    FROM dbo.CustomerContact AS cc
    WHERE cc.IsDeleted = 0
      AND cc.IsSimulated = 0
      AND cc.IsActive = 1
)
SELECT
    c.Id                    AS CustomerCompanyId,
    c.CustomerNumber,
    c.LegalName,
    c.TradeName,
    c.TaxNumber,
    st.StatusCode,
    st.StatusName,
    cur.Code                AS CurrencyCode,
    c.CreditLimit,
    pt.Name                 AS PaymentTermName,
    pt.DueDays,
    pc.FullName             AS PrimaryContactName,
    pc.Email                AS PrimaryContactEmail,
    pc.Phone                AS PrimaryContactPhone,
    ISNULL(o.OutstandingBalanceBase, 0) AS OutstandingBalanceBase,
    c.IsActive
FROM dbo.CustomerCompany AS c
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = c.StatusId
INNER JOIN dbo.Currency AS cur
    ON cur.Id = c.CurrencyId
   AND cur.IsDeleted = 0
INNER JOIN dbo.PaymentTerm AS pt
    ON pt.Id = c.PaymentTermId
   AND pt.IsDeleted = 0
LEFT JOIN PrimaryContact AS pc
    ON pc.CustomerCompanyId = c.Id
   AND pc.rn = 1
LEFT JOIN Outstanding AS o
    ON o.CustomerCompanyId = c.Id
WHERE c.IsDeleted = 0
  AND c.IsSimulated = 0;
GO
