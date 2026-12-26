SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_PeriodCloseChecklist
AS
SELECT
    pc.Id                   AS PeriodClosingId,
    fp.Id                   AS FiscalPeriodId,
    fp.Code                 AS FiscalPeriodCode,
    fp.Name                 AS FiscalPeriodName,
    fp.FiscalYear,
    fp.PeriodNo,
    fp.StartDate,
    fp.EndDate,
    pst.StatusName          AS PeriodStatusName,
    pc.StatementsSignedOffAt,
    pc.ReconciliationsApprovedAt,
    pc.DepreciationCompletedAt,
    pc.RevaluationCompletedAt,
    pc.ClosedAt,
    cst.StatusCode          AS ClosingStatusCode,
    cst.StatusName          AS ClosingStatusName
FROM dbo.PeriodClosing AS pc
INNER JOIN dbo.FiscalPeriod AS fp
    ON fp.Id = pc.FiscalPeriodId
   AND fp.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS pst
    ON pst.StatusId = fp.StatusId
INNER JOIN dbo.vw_StatusLookup AS cst
    ON cst.StatusId = pc.StatusId
WHERE pc.IsDeleted = 0
  AND pc.IsSimulated = 0;
GO
