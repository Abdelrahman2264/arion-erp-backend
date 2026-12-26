SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_BankReconciliationStatus
AS
SELECT
    br.Id                   AS BankReconciliationId,
    ba.Id                   AS BankAccountId,
    ba.Name                 AS BankAccountName,
    ba.AccountNumber,
    cur.Code                AS CurrencyCode,
    fp.Id                   AS FiscalPeriodId,
    fp.Code                 AS FiscalPeriodCode,
    br.BookBalance,
    br.StatementBalance,
    br.OutstandingPaymentsTotal,
    br.DepositsInTransitTotal,
    br.DifferenceAmount,
    appr.DisplayName        AS ApprovedByName,
    br.ApprovedAt,
    st.StatusCode,
    st.StatusName
FROM dbo.BankReconciliation AS br
INNER JOIN dbo.BankAccount AS ba
    ON ba.Id = br.BankAccountId
   AND ba.IsDeleted = 0
   AND ba.IsSimulated = 0
INNER JOIN dbo.Currency AS cur
    ON cur.Id = ba.CurrencyId
   AND cur.IsDeleted = 0
INNER JOIN dbo.FiscalPeriod AS fp
    ON fp.Id = br.FiscalPeriodId
   AND fp.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = br.StatusId
LEFT JOIN dbo.UserAccount AS appr
    ON appr.Id = br.ApprovedById
   AND appr.IsDeleted = 0
WHERE br.IsDeleted = 0
  AND br.IsSimulated = 0;
GO
