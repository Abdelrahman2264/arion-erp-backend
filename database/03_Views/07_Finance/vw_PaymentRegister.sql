SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_PaymentRegister
AS
SELECT
    p.Id                    AS PaymentId,
    p.PaymentNumber,
    p.PaymentDate,
    p.Direction,
    p.Purpose,
    p.PaymentMethod,
    p.Reference,
    COALESCE(cc.LegalName, s.LegalName, pr.RunNumber) AS CounterpartyName,
    CASE
        WHEN p.CustomerCompanyId IS NOT NULL THEN N'Customer'
        WHEN p.SupplierId IS NOT NULL        THEN N'Supplier'
        WHEN p.PayrollRunId IS NOT NULL      THEN N'Payroll'
        ELSE N'Other'
    END                     AS CounterpartyType,
    ba.Name                 AS BankAccountName,
    f.Name                  AS FactoryName,
    cur.Code                AS CurrencyCode,
    p.Amount,
    p.AmountBase,
    wtc.Code                AS WithholdingTaxCode,
    p.WithholdingAmount,
    st.StatusCode,
    st.StatusName,
    p.JournalEntryId
FROM dbo.Payment AS p
INNER JOIN dbo.Currency AS cur
    ON cur.Id = p.CurrencyId
   AND cur.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = p.StatusId
LEFT JOIN dbo.CustomerCompany AS cc
    ON cc.Id = p.CustomerCompanyId
   AND cc.IsDeleted = 0
LEFT JOIN dbo.Supplier AS s
    ON s.Id = p.SupplierId
   AND s.IsDeleted = 0
LEFT JOIN dbo.PayrollRun AS pr
    ON pr.Id = p.PayrollRunId
   AND pr.IsDeleted = 0
LEFT JOIN dbo.BankAccount AS ba
    ON ba.Id = p.BankAccountId
   AND ba.IsDeleted = 0
LEFT JOIN dbo.Factory AS f
    ON f.Id = p.FactoryId
   AND f.IsDeleted = 0
LEFT JOIN dbo.WithholdingTaxCode AS wtc
    ON wtc.Id = p.WithholdingTaxCodeId
   AND wtc.IsDeleted = 0
WHERE p.IsDeleted = 0
  AND p.IsSimulated = 0;
GO
