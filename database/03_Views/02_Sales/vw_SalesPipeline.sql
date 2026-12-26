SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_SalesPipeline
AS
SELECT
    l.Id                    AS LeadId,
    l.LeadNumber,
    l.CompanyName           AS LeadCompanyName,
    ls.StatusName           AS LeadStatus,
    o.Id                    AS OpportunityId,
    o.OpportunityNumber,
    ps.Name                 AS PipelineStageName,
    ps.ProbabilityPercent,
    ps.IsClosed             AS StageIsClosed,
    ps.IsWon                AS StageIsWon,
    o.ExpectedValue,
    o.ExpectedCloseDate,
    os.StatusName           AS OpportunityStatus,
    q.Id                    AS QuotationId,
    q.QuotationNumber,
    qs.StatusName           AS QuotationStatus,
    q.SentAt                AS QuotationSentAt,
    so.Id                   AS SalesOrderId,
    so.OrderNumber,
    sos.StatusName          AS SalesOrderStatus,
    so.TotalAmountBase      AS OrderTotalAmountBase,
    COALESCE(o.OwnerId, l.OwnerId)           AS OwnerId,
    usr.DisplayName                          AS OwnerName,
    COALESCE(o.OwningFactoryId, l.OwningFactoryId) AS OwningFactoryId,
    f.Name                                   AS OwningFactoryName
FROM dbo.Lead AS l
LEFT JOIN dbo.vw_StatusLookup AS ls
    ON ls.StatusId = l.StatusId
LEFT JOIN dbo.Opportunity AS o
    ON o.LeadId = l.Id
   AND o.IsDeleted = 0
   AND o.IsSimulated = 0
LEFT JOIN dbo.PipelineStage AS ps
    ON ps.Id = o.PipelineStageId
   AND ps.IsDeleted = 0
LEFT JOIN dbo.vw_StatusLookup AS os
    ON os.StatusId = o.StatusId
LEFT JOIN dbo.Quotation AS q
    ON q.OpportunityId = o.Id
   AND q.IsDeleted = 0
   AND q.IsSimulated = 0
LEFT JOIN dbo.vw_StatusLookup AS qs
    ON qs.StatusId = q.StatusId
LEFT JOIN dbo.QuotationVersion AS qv
    ON qv.Id = q.AcceptedVersionId
   AND qv.IsDeleted = 0
LEFT JOIN dbo.SalesOrder AS so
    ON so.QuotationVersionId = qv.Id
   AND so.IsDeleted = 0
   AND so.IsSimulated = 0
LEFT JOIN dbo.vw_StatusLookup AS sos
    ON sos.StatusId = so.StatusId
LEFT JOIN dbo.UserAccount AS usr
    ON usr.Id = COALESCE(o.OwnerId, l.OwnerId)
   AND usr.IsDeleted = 0
LEFT JOIN dbo.Factory AS f
    ON f.Id = COALESCE(o.OwningFactoryId, l.OwningFactoryId)
   AND f.IsDeleted = 0
WHERE l.IsDeleted = 0
  AND l.IsSimulated = 0;
GO
