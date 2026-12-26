SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_TrialBalance
AS
SELECT
    jd.FiscalPeriodId,
    jd.FiscalPeriodCode,
    jd.FiscalYear,
    jd.PeriodNo,
    jd.AccountId,
    jd.AccountCode,
    jd.AccountName,
    jd.AccountType,
    jd.NormalSide,
    SUM(jd.DebitBase)       AS TotalDebitBase,
    SUM(jd.CreditBase)      AS TotalCreditBase,
    SUM(jd.DebitBase - jd.CreditBase) AS NetBalanceBase
FROM dbo.vw_JournalDetail AS jd
GROUP BY
    jd.FiscalPeriodId, jd.FiscalPeriodCode, jd.FiscalYear, jd.PeriodNo,
    jd.AccountId, jd.AccountCode, jd.AccountName, jd.AccountType, jd.NormalSide;
GO
