SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_ForecastCurrent
AS
WITH ApprovedOverride AS (
    SELECT
        fo.ForecastValueId,
        fo.RequestedQuantity,
        fo.Reason,
        fo.ApprovedAt,
        ROW_NUMBER() OVER (PARTITION BY fo.ForecastValueId ORDER BY fo.ApprovedAt DESC, fo.Id DESC) AS rn
    FROM dbo.ForecastOverride AS fo
    INNER JOIN dbo.vw_StatusLookup AS st
        ON st.StatusId = fo.StatusId
       AND st.StatusCode = N'Approved'
    WHERE fo.IsDeleted = 0
      AND fo.IsSimulated = 0
)
SELECT
    fr.Id                   AS ForecastRunId,
    fr.Granularity,
    fr.HorizonMonths,
    fr.RunAt,
    fv.Id                   AS ForecastValueId,
    fv.ProductLineId,
    pl.Code                 AS ProductLineCode,
    pl.Name                 AS ProductLineName,
    fv.FactoryId,
    f.Name                  AS FactoryName,
    fv.PeriodStart,
    fv.PeriodEnd,
    fv.PredictedQuantity,
    fv.LowerBound,
    fv.UpperBound,
    ao.RequestedQuantity    AS OverrideQuantity,
    ao.Reason               AS OverrideReason,
    COALESCE(ao.RequestedQuantity, fv.PredictedQuantity) AS EffectiveForecastQuantity,
    CAST(CASE WHEN ao.RequestedQuantity IS NOT NULL THEN 1 ELSE 0 END AS BIT) AS HasApprovedOverride
FROM dbo.ForecastRun AS fr
INNER JOIN dbo.ForecastValue AS fv
    ON fv.ForecastRunId = fr.Id
   AND fv.IsDeleted = 0
INNER JOIN dbo.ProductLine AS pl
    ON pl.Id = fv.ProductLineId
   AND pl.IsDeleted = 0
LEFT JOIN dbo.Factory AS f
    ON f.Id = fv.FactoryId
   AND f.IsDeleted = 0
LEFT JOIN ApprovedOverride AS ao
    ON ao.ForecastValueId = fv.Id
   AND ao.rn = 1
WHERE fr.IsDeleted = 0
  AND fr.IsSimulated = 0
  AND fr.IsCurrent = 1;
GO
