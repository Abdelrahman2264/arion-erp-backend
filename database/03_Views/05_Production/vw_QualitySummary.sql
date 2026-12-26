SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_QualitySummary
AS
SELECT
    pl.Id                   AS ProductLineId,
    pl.Code                 AS ProductLineCode,
    pl.Name                 AS ProductLineName,
    dt.Id                   AS DefectTypeId,
    dt.Code                 AS DefectTypeCode,
    dt.Name                 AS DefectTypeName,
    COUNT(DISTINCT ins.Id)  AS InspectionCount,
    COUNT(DISTINCT dr.Id)   AS DefectRecordCount,
    ISNULL(SUM(dr.Quantity), 0) AS TotalDefectQuantity,
    COUNT(DISTINCT ncr.Id)  AS NcrCount,
    COUNT(DISTINCT sr.Id)   AS ScrapCount,
    COUNT(DISTINCT rw.Id)   AS ReworkCycleCount
FROM dbo.DefectRecord AS dr
INNER JOIN dbo.DefectType AS dt
    ON dt.Id = dr.DefectTypeId
   AND dt.IsDeleted = 0
INNER JOIN dbo.InspectionLine AS il
    ON il.Id = dr.InspectionLineId
   AND il.IsDeleted = 0
INNER JOIN dbo.Inspection AS ins
    ON ins.Id = il.InspectionId
   AND ins.IsDeleted = 0
   AND ins.IsSimulated = 0
LEFT JOIN dbo.ProductionBatch AS pb
    ON pb.Id = ins.ProductionBatchId
   AND pb.IsDeleted = 0
   AND pb.IsSimulated = 0
LEFT JOIN dbo.ProductionOrder AS po
    ON po.Id = pb.ProductionOrderId
   AND po.IsDeleted = 0
   AND po.IsSimulated = 0
LEFT JOIN dbo.ProductModel AS pm
    ON pm.Id = po.ProductModelId
   AND pm.IsDeleted = 0
LEFT JOIN dbo.ProductLine AS pl
    ON pl.Id = pm.ProductLineId
   AND pl.IsDeleted = 0
LEFT JOIN dbo.NonConformanceReport AS ncr
    ON ncr.InspectionId = ins.Id
   AND ncr.IsDeleted = 0
   AND ncr.IsSimulated = 0
LEFT JOIN dbo.ScrapRecord AS sr
    ON sr.NonConformanceReportId = ncr.Id
   AND sr.IsDeleted = 0
   AND sr.IsSimulated = 0
LEFT JOIN dbo.ReworkCycle AS rw
    ON rw.NonConformanceReportId = ncr.Id
   AND rw.IsDeleted = 0
WHERE dr.IsDeleted = 0
GROUP BY
    pl.Id, pl.Code, pl.Name,
    dt.Id, dt.Code, dt.Name;
GO
