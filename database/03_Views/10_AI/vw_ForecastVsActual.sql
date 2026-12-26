SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_ForecastVsActual
AS
SELECT
    fc.ForecastRunId,
    fc.ProductLineId,
    fc.ProductLineCode,
    fc.ProductLineName,
    fc.FactoryId,
    fc.FactoryName,
    fc.PeriodStart,
    fc.PeriodEnd,
    fc.PredictedQuantity,
    fc.EffectiveForecastQuantity,
    msh.QuantitySold        AS ActualQuantitySold,
    msh.RevenueBase         AS ActualRevenueBase,
    msh.QuantitySold - fc.EffectiveForecastQuantity AS VarianceQuantity
FROM dbo.vw_ForecastCurrent AS fc
LEFT JOIN dbo.MonthlySalesHistory AS msh
    ON msh.ProductLineId = fc.ProductLineId
   AND (msh.FactoryId = fc.FactoryId OR (msh.FactoryId IS NULL AND fc.FactoryId IS NULL))
   AND msh.MonthStart = fc.PeriodStart
   AND msh.IsDeleted = 0;
GO
