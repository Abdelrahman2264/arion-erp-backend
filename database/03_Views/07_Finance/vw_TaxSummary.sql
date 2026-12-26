SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_TaxSummary
AS
SELECT
    tle.FiscalPeriodId,
    fp.Code                 AS FiscalPeriodCode,
    fp.FiscalYear,
    fp.PeriodNo,
    tc.Id                   AS TaxCodeId,
    tc.Code                 AS TaxCode,
    tc.Name                 AS TaxCodeName,
    tc.TaxType,
    tle.Direction,
    SUM(tle.TaxableAmountBase) AS TotalTaxableAmountBase,
    SUM(tle.TaxAmountBase)     AS TotalTaxAmountBase,
    COUNT(*)                   AS EntryCount
FROM dbo.TaxLedgerEntry AS tle
INNER JOIN dbo.FiscalPeriod AS fp
    ON fp.Id = tle.FiscalPeriodId
   AND fp.IsDeleted = 0
INNER JOIN dbo.TaxCode AS tc
    ON tc.Id = tle.TaxCodeId
   AND tc.IsDeleted = 0
GROUP BY
    tle.FiscalPeriodId, fp.Code, fp.FiscalYear, fp.PeriodNo,
    tc.Id, tc.Code, tc.Name, tc.TaxType, tle.Direction;
GO
