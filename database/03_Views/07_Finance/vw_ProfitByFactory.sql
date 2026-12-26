SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_ProfitByFactory
AS
SELECT
    jd.FactoryId,
    jd.FactoryCode,
    jd.FactoryName,
    jd.FiscalPeriodId,
    jd.FiscalPeriodCode,
    jd.FiscalYear,
    jd.PeriodNo,
    SUM(CASE WHEN jd.AccountType = N'Revenue' THEN jd.CreditBase - jd.DebitBase ELSE 0 END) AS RevenueBase,
    SUM(CASE WHEN jd.AccountType = N'Expense' THEN jd.DebitBase - jd.CreditBase ELSE 0 END) AS ExpenseBase,
    SUM(CASE WHEN jd.AccountType = N'Revenue' THEN jd.CreditBase - jd.DebitBase
             WHEN jd.AccountType = N'Expense' THEN -(jd.DebitBase - jd.CreditBase)
             ELSE 0 END) AS NetProfitBase
FROM dbo.vw_JournalDetail AS jd
WHERE jd.AccountType IN (N'Revenue', N'Expense')
GROUP BY
    jd.FactoryId, jd.FactoryCode, jd.FactoryName,
    jd.FiscalPeriodId, jd.FiscalPeriodCode, jd.FiscalYear, jd.PeriodNo;
GO
