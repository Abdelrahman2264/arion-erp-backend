SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_ActiveModelVersions
AS
WITH LatestMetric AS (
    SELECT
        em.*,
        ROW_NUMBER() OVER (PARTITION BY em.AiModelVersionId, em.MetricCode ORDER BY em.EvaluatedAt DESC, em.Id DESC) AS rn
    FROM dbo.EvaluationMetric AS em
    WHERE em.IsDeleted = 0
)
SELECT
    m.Id                    AS AiModelId,
    m.Code                  AS ModelCode,
    m.Name                  AS ModelName,
    m.Purpose,
    mv.Id                   AS AiModelVersionId,
    mv.VersionNo,
    mv.Algorithm,
    mv.TrainedAt,
    mv.ActivatedAt,
    lm.MetricCode,
    lm.MetricValue,
    lm.BaselineValue,
    lm.MeetsTarget,
    lm.EvaluatedAt
FROM dbo.AiModel AS m
INNER JOIN dbo.AiModelVersion AS mv
    ON mv.AiModelId = m.Id
   AND mv.IsDeleted = 0
   AND mv.IsSimulated = 0
   AND mv.IsActiveVersion = 1
LEFT JOIN LatestMetric AS lm
    ON lm.AiModelVersionId = mv.Id
   AND lm.rn = 1
WHERE m.IsDeleted = 0
  AND m.IsActive = 1;
GO
