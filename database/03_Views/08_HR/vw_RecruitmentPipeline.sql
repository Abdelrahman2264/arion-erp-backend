SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_RecruitmentPipeline
AS
WITH AppCounts AS (
    SELECT
        ja.VacancyId,
        st.StatusCode,
        COUNT(*) AS Cnt
    FROM dbo.JobApplication AS ja
    INNER JOIN dbo.vw_StatusLookup AS st
        ON st.StatusId = ja.StatusId
    WHERE ja.IsDeleted = 0
      AND ja.IsSimulated = 0
    GROUP BY ja.VacancyId, st.StatusCode
),
OfferCounts AS (
    SELECT
        ja.VacancyId,
        COUNT(jo.Id) AS TotalOffers,
        COUNT(CASE WHEN ost.StatusCode = N'Accepted' THEN 1 END) AS AcceptedOffers
    FROM dbo.JobOffer AS jo
    INNER JOIN dbo.JobApplication AS ja
        ON ja.Id = jo.JobApplicationId
       AND ja.IsDeleted = 0
    INNER JOIN dbo.vw_StatusLookup AS ost
        ON ost.StatusId = jo.StatusId
    WHERE jo.IsDeleted = 0
      AND jo.IsSimulated = 0
    GROUP BY ja.VacancyId
)
SELECT
    v.Id                    AS VacancyId,
    v.VacancyNumber,
    f.Name                  AS FactoryName,
    d.Name                  AS DepartmentName,
    p.Name                  AS PositionName,
    v.OpenPositions,
    vst.StatusName          AS VacancyStatusName,
    v.OpenedOn,
    v.ClosesOn,
    ISNULL(SUM(ac.Cnt), 0) AS TotalApplications,
    ISNULL(SUM(CASE WHEN ac.StatusCode = N'Applied'   THEN ac.Cnt END), 0) AS AppliedCount,
    ISNULL(SUM(CASE WHEN ac.StatusCode = N'Screened'  THEN ac.Cnt END), 0) AS ScreenedCount,
    ISNULL(SUM(CASE WHEN ac.StatusCode = N'Interview' THEN ac.Cnt END), 0) AS InterviewCount,
    ISNULL(SUM(CASE WHEN ac.StatusCode = N'Offer'     THEN ac.Cnt END), 0) AS OfferStageCount,
    ISNULL(SUM(CASE WHEN ac.StatusCode = N'Hired'     THEN ac.Cnt END), 0) AS HiredCount,
    ISNULL(SUM(CASE WHEN ac.StatusCode = N'Rejected'  THEN ac.Cnt END), 0) AS RejectedCount,
    ISNULL(MAX(oc.TotalOffers), 0)    AS TotalOffers,
    ISNULL(MAX(oc.AcceptedOffers), 0) AS AcceptedOffers
FROM dbo.Vacancy AS v
INNER JOIN dbo.Factory AS f
    ON f.Id = v.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.Department AS d
    ON d.Id = v.DepartmentId
   AND d.IsDeleted = 0
INNER JOIN dbo.Position AS p
    ON p.Id = v.PositionId
   AND p.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS vst
    ON vst.StatusId = v.StatusId
LEFT JOIN AppCounts AS ac
    ON ac.VacancyId = v.Id
LEFT JOIN OfferCounts AS oc
    ON oc.VacancyId = v.Id
WHERE v.IsDeleted = 0
  AND v.IsSimulated = 0
GROUP BY
    v.Id, v.VacancyNumber, f.Name, d.Name, p.Name,
    v.OpenPositions, vst.StatusName, v.OpenedOn, v.ClosesOn;
GO
