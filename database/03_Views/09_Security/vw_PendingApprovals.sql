SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_PendingApprovals
AS
SELECT
    ar.Id                   AS ApprovalRequestId,
    ar.RequestNumber,
    atp.Code                AS ApprovalTypeCode,
    atp.Name                AS ApprovalTypeName,
    dt.Code                 AS DocumentTypeCode,
    ar.SubjectRecordId,
    req.DisplayName         AS RequesterName,
    f.Name                  AS FactoryName,
    ar.Amount,
    cur.Code                AS CurrencyCode,
    ar.AmountBase,
    ar.Reason,
    ar.CurrentStepNo,
    ar.RequestedAt,
    ast.Id                  AS CurrentApprovalStepId,
    ast.Decision            AS StepDecision,
    tier.Name               AS TierName,
    tier.IsReviewOnly,
    perm.Code               AS RequiredPermissionCode
FROM dbo.ApprovalRequest AS ar
INNER JOIN dbo.ApprovalType AS atp
    ON atp.Id = ar.ApprovalTypeId
   AND atp.IsDeleted = 0
INNER JOIN dbo.DocumentType AS dt
    ON dt.Id = ar.DocumentTypeId
   AND dt.IsDeleted = 0
INNER JOIN dbo.UserAccount AS req
    ON req.Id = ar.RequesterId
   AND req.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = ar.StatusId
   AND st.StatusCode = N'Pending'
LEFT JOIN dbo.Factory AS f
    ON f.Id = ar.FactoryId
   AND f.IsDeleted = 0
LEFT JOIN dbo.Currency AS cur
    ON cur.Id = ar.CurrencyId
   AND cur.IsDeleted = 0
LEFT JOIN dbo.ApprovalStep AS ast
    ON ast.ApprovalRequestId = ar.Id
   AND ast.StepNo = ar.CurrentStepNo
   AND ast.IsDeleted = 0
LEFT JOIN dbo.ApprovalTier AS tier
    ON tier.Id = ast.ApprovalTierId
   AND tier.IsDeleted = 0
LEFT JOIN dbo.Permission AS perm
    ON perm.Id = tier.PermissionId
   AND perm.IsDeleted = 0
WHERE ar.IsDeleted = 0
  AND ar.IsSimulated = 0;
GO
