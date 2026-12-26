SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_BudgetVsActual
AS
WITH Actuals AS (
    SELECT
        jd.FiscalPeriodId,
        jd.CostCenterId,
        SUM(CASE WHEN jd.AccountType = N'Expense' THEN jd.DebitBase - jd.CreditBase ELSE 0 END) AS ActualAmountBase
    FROM dbo.vw_JournalDetail AS jd
    WHERE jd.CostCenterId IS NOT NULL
    GROUP BY jd.FiscalPeriodId, jd.CostCenterId
)
SELECT
    b.Id                    AS BudgetId,
    b.Code                  AS BudgetCode,
    b.Name                  AS BudgetName,
    b.FiscalYear,
    b.VersionNo,
    fp.Id                   AS FiscalPeriodId,
    fp.Code                 AS FiscalPeriodCode,
    cc.Id                   AS CostCenterId,
    cc.Code                 AS CostCenterCode,
    cc.Name                 AS CostCenterName,
    bl.BudgetAmountBase,
    ISNULL(a.ActualAmountBase, 0) AS ActualAmountBase,
    bl.BudgetAmountBase - ISNULL(a.ActualAmountBase, 0) AS VarianceBase
FROM dbo.BudgetLine AS bl
INNER JOIN dbo.Budget AS b
    ON b.Id = bl.BudgetId
   AND b.IsDeleted = 0
   AND b.IsSimulated = 0
INNER JOIN dbo.FiscalPeriod AS fp
    ON fp.Id = bl.FiscalPeriodId
   AND fp.IsDeleted = 0
INNER JOIN dbo.CostCenter AS cc
    ON cc.Id = bl.CostCenterId
   AND cc.IsDeleted = 0
LEFT JOIN Actuals AS a
    ON a.FiscalPeriodId = bl.FiscalPeriodId
   AND a.CostCenterId = bl.CostCenterId
WHERE bl.IsDeleted = 0;
GO
