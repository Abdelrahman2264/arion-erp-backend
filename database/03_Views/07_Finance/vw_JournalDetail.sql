SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_JournalDetail
AS
SELECT
    je.Id                   AS JournalEntryId,
    je.EntryNumber,
    je.EntryDate,
    fp.Id                   AS FiscalPeriodId,
    fp.Code                 AS FiscalPeriodCode,
    fp.FiscalYear,
    fp.PeriodNo,
    je.FactoryId,
    f.Code                  AS FactoryCode,
    f.Name                  AS FactoryName,
    et.Code                 AS EventTypeCode,
    dt.Code                 AS SourceDocumentTypeCode,
    je.SourceRecordId,
    je.Description          AS EntryDescription,
    je.ReversesJournalEntryId,
    jl.Id                   AS JournalLineId,
    a.Id                    AS AccountId,
    a.AccountCode,
    a.Name                  AS AccountName,
    a.AccountType,
    a.NormalSide,
    cc.Id                   AS CostCenterId,
    cc.Code                 AS CostCenterCode,
    cc.Name                 AS CostCenterName,
    jl.DebitBase,
    jl.CreditBase,
    jl.DebitBase - jl.CreditBase AS NetDebitBase,
    jl.OriginalAmount,
    cur.Code                AS OriginalCurrencyCode,
    jl.ExchangeRate,
    tc.Code                 AS TaxCode,
    jl.Description          AS LineDescription
FROM dbo.JournalEntry AS je
INNER JOIN dbo.JournalLine AS jl
    ON jl.JournalEntryId = je.Id
INNER JOIN dbo.FiscalPeriod AS fp
    ON fp.Id = je.FiscalPeriodId
   AND fp.IsDeleted = 0
INNER JOIN dbo.Account AS a
    ON a.Id = jl.AccountId
   AND a.IsDeleted = 0
LEFT JOIN dbo.Factory AS f
    ON f.Id = je.FactoryId
   AND f.IsDeleted = 0
LEFT JOIN dbo.EventType AS et
    ON et.Id = je.EventTypeId
   AND et.IsDeleted = 0
LEFT JOIN dbo.DocumentType AS dt
    ON dt.Id = je.SourceDocumentTypeId
   AND dt.IsDeleted = 0
LEFT JOIN dbo.CostCenter AS cc
    ON cc.Id = jl.CostCenterId
   AND cc.IsDeleted = 0
LEFT JOIN dbo.Currency AS cur
    ON cur.Id = jl.OriginalCurrencyId
   AND cur.IsDeleted = 0
LEFT JOIN dbo.TaxCode AS tc
    ON tc.Id = jl.TaxCodeId
   AND tc.IsDeleted = 0
WHERE je.IsSimulated = 0;
GO
