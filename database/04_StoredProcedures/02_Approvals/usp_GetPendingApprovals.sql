-- =============================================================================
-- usp_GetPendingApprovals
-- Module: 02_Approvals
-- Returns pending ApprovalRequest rows filtered optionally by approver user
-- (respecting SEC-015 maker-checker and tier permission), factory, or doc type.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetPendingApprovals
    @ApproverUserId     BIGINT       = NULL,
    @FactoryId          BIGINT       = NULL,
    @DocumentTypeCode   NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        pa.ApprovalRequestId,
        pa.RequestNumber,
        pa.ApprovalTypeCode,
        pa.ApprovalTypeName,
        pa.DocumentTypeCode,
        pa.SubjectRecordId,
        pa.RequesterName,
        pa.FactoryName,
        pa.Amount,
        pa.CurrencyCode,
        pa.AmountBase,
        pa.Reason,
        pa.CurrentStepNo,
        pa.RequestedAt,
        pa.CurrentApprovalStepId,
        pa.StepDecision,
        pa.TierName,
        pa.IsReviewOnly,
        pa.RequiredPermissionCode
    FROM dbo.vw_PendingApprovals AS pa
    INNER JOIN dbo.ApprovalRequest AS ar
        ON ar.Id = pa.ApprovalRequestId
       AND ar.IsDeleted = 0
    WHERE (@FactoryId IS NULL OR ar.FactoryId = @FactoryId)
      AND (@DocumentTypeCode IS NULL OR pa.DocumentTypeCode = @DocumentTypeCode)
      AND (
          @ApproverUserId IS NULL
          OR (
              ar.RequesterId <> @ApproverUserId
              AND (
                  pa.RequiredPermissionCode IS NULL
                  OR EXISTS (
                      SELECT 1
                      FROM dbo.vw_UserPermissions AS up
                      WHERE up.UserAccountId = @ApproverUserId
                        AND up.PermissionCode = pa.RequiredPermissionCode
                        AND (ar.FactoryId IS NULL OR up.FactoryId = ar.FactoryId)
                  )
              )
          )
      )
    ORDER BY pa.RequestedAt ASC, pa.ApprovalRequestId ASC;
END;
GO
