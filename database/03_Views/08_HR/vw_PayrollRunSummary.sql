SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_PayrollRunSummary
AS
SELECT
    pr.Id                   AS PayrollRunId,
    pr.RunNumber,
    pr.PayrollMonth,
    fp.Code                 AS FiscalPeriodCode,
    pr.EmployeeCount,
    pr.TotalGrossBase,
    pr.TotalDeductionsBase,
    pr.TotalIncomeTaxBase,
    pr.TotalEmployeeInsuranceBase,
    pr.TotalEmployerInsuranceBase,
    pr.TotalNetBase,
    pr.PostedAt,
    pr.JournalEntryId,
    st.StatusCode,
    st.StatusName
FROM dbo.PayrollRun AS pr
INNER JOIN dbo.FiscalPeriod AS fp
    ON fp.Id = pr.FiscalPeriodId
   AND fp.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = pr.StatusId
WHERE pr.IsDeleted = 0
  AND pr.IsSimulated = 0;
GO
