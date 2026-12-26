-- =============================================================================
-- usp_CalculateTrialBalance
-- Module: 09_Finance
-- Returns trial balance rows from dbo.vw_TrialBalance for a FiscalPeriod
-- (or all periods if @FiscalPeriodId IS NULL).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CalculateTrialBalance
    @FiscalPeriodId BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        tb.FiscalPeriodId,
        tb.FiscalPeriodCode,
        tb.FiscalYear,
        tb.PeriodNo,
        tb.AccountId,
        tb.AccountCode,
        tb.AccountName,
        tb.AccountType,
        tb.NormalSide,
        tb.TotalDebitBase,
        tb.TotalCreditBase,
        tb.NetBalanceBase
    FROM dbo.vw_TrialBalance AS tb
    WHERE @FiscalPeriodId IS NULL OR tb.FiscalPeriodId = @FiscalPeriodId
    ORDER BY tb.FiscalYear, tb.PeriodNo, tb.AccountCode;
END;
GO
