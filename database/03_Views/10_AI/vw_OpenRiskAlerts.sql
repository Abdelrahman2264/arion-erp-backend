SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_OpenRiskAlerts
AS
SELECT
    ra.Id                   AS RiskAlertId,
    ra.ThresholdScore,
    ra.RaisedAt,
    ra.RecommendedAction,
    ra.AcknowledgedAt,
    ack.DisplayName         AS AcknowledgedByName,
    st.StatusCode,
    st.StatusName,
    rs.Id                   AS RiskScoreId,
    rs.SubjectType,
    rs.ProductModelId,
    rs.ProductionBatchId,
    rs.StockBatchId,
    rs.Score,
    rs.RiskLevel,
    rs.ComputedAt,
    rf.FactorName,
    rf.FactorValue,
    rf.Contribution,
    rf.FactorRank
FROM dbo.RiskAlert AS ra
INNER JOIN dbo.RiskScore AS rs
    ON rs.Id = ra.RiskScoreId
   AND rs.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = ra.StatusId
LEFT JOIN dbo.UserAccount AS ack
    ON ack.Id = ra.AcknowledgedById
   AND ack.IsDeleted = 0
LEFT JOIN dbo.RiskFactor AS rf
    ON rf.RiskScoreId = rs.Id
   AND rf.IsDeleted = 0
WHERE ra.IsDeleted = 0
  AND ra.IsSimulated = 0
  AND st.StatusCode IN (N'Open', N'Acknowledged');
GO
