SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_ProductionOrderProgress
AS
SELECT
    po.Id                   AS ProductionOrderId,
    po.ProductionOrderNumber,
    po.FactoryId,
    f.Name                  AS FactoryName,
    po.ProductModelId,
    i.ItemCode,
    i.Name                  AS ProductName,
    po.Quantity             AS PlannedQuantity,
    po.CompletedQuantity,
    po.ScrappedQuantity,
    po.Quantity - po.CompletedQuantity - po.ScrappedQuantity AS RemainingQuantity,
    po.PlannedStartDate,
    po.PlannedEndDate,
    po.ActualStartAt,
    po.ActualEndAt,
    po.ActualDurationDays,
    mlt.StandardDays        AS StandardLeadTimeDays,
    po.ActualDurationDays - mlt.StandardDays AS LeadTimeVarianceDays,
    sup.DisplayName         AS SupervisorName,
    st.StatusCode,
    st.StatusName
FROM dbo.ProductionOrder AS po
INNER JOIN dbo.Factory AS f
    ON f.Id = po.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.ProductModel AS pm
    ON pm.Id = po.ProductModelId
   AND pm.IsDeleted = 0
INNER JOIN dbo.Item AS i
    ON i.Id = pm.ItemId
   AND i.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = po.StatusId
LEFT JOIN dbo.UserAccount AS sup
    ON sup.Id = po.SupervisorId
   AND sup.IsDeleted = 0
LEFT JOIN dbo.ModelLeadTime AS mlt
    ON mlt.ProductModelId = po.ProductModelId
   AND mlt.FactoryId = po.FactoryId
   AND mlt.IsDeleted = 0
   AND mlt.IsSimulated = 0
   AND mlt.IsActive = 1
WHERE po.IsDeleted = 0
  AND po.IsSimulated = 0;
GO
