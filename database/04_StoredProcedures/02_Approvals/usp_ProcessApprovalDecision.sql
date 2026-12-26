-- =============================================================================
-- usp_ProcessApprovalDecision
-- Module: 02_Approvals
-- Records an approver's decision on the current dbo.ApprovalStep, enforces
-- maker-checker (SEC-015: approver <> requester), checks tier permission,
-- advances CurrentStepNo or finalizes dbo.ApprovalRequest status.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ProcessApprovalDecision
    @ApprovalRequestId  BIGINT,
    @ActorUserId        BIGINT,
    @Decision           NVARCHAR(10),   -- 'Approved', 'Rejected', 'Reviewed'
    @Comment            NVARCHAR(1000)  = NULL,
    @NewStatusCode      NVARCHAR(40)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Decision NOT IN (N'Approved', N'Rejected', N'Reviewed')
        THROW 51211, N'Decision must be Approved, Rejected, or Reviewed.', 1;

    IF @Decision = N'Rejected' AND (@Comment IS NULL OR LEN(LTRIM(RTRIM(@Comment))) = 0)
        THROW 51212, N'A comment/reason is required when rejecting an approval request.', 1;

    DECLARE @OwnTran BIT = 0;
    DECLARE @RequesterId BIGINT;
    DECLARE @FactoryId BIGINT;
    DECLARE @CurrentStepNo INT;
    DECLARE @StatusDocTypeId BIGINT;
    DECLARE @CurrentStatusCode NVARCHAR(40);
    DECLARE @StepId BIGINT;
    DECLARE @RequiredPermId BIGINT;
    DECLARE @IsReviewOnly BIT;
    DECLARE @NextStepNo INT;
    DECLARE @FinalStatusId BIGINT;
    DECLARE @Now DATETIME2(3) = SYSUTCDATETIME();

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        SELECT
            @RequesterId       = ar.RequesterId,
            @FactoryId         = ar.FactoryId,
            @CurrentStepNo     = ar.CurrentStepNo,
            @StatusDocTypeId   = ar.StatusDocumentTypeId,
            @CurrentStatusCode = sd.Code
        FROM dbo.ApprovalRequest AS ar WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd
            ON sd.Id = ar.StatusId
           AND sd.IsDeleted = 0
        WHERE ar.Id = @ApprovalRequestId
          AND ar.IsDeleted = 0;

        IF @RequesterId IS NULL
            THROW 51213, N'ApprovalRequest does not exist.', 1;

        IF @CurrentStatusCode <> N'Pending'
            THROW 51214, N'ApprovalRequest is no longer Pending.', 1;

        -- SEC-015 Maker-Checker: requester cannot approve/reject their own request
        IF @ActorUserId = @RequesterId
            THROW 51215, N'Maker-Checker violation (SEC-015): requester cannot decide their own approval request.', 1;

        SELECT
            @StepId         = s.Id,
            @RequiredPermId = t.PermissionId,
            @IsReviewOnly   = t.IsReviewOnly
        FROM dbo.ApprovalStep AS s WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.ApprovalTier AS t
            ON t.Id = s.ApprovalTierId
           AND t.IsDeleted = 0
        WHERE s.ApprovalRequestId = @ApprovalRequestId
          AND s.StepNo = @CurrentStepNo
          AND s.Decision = N'Pending'
          AND s.IsDeleted = 0;

        IF @StepId IS NULL
            THROW 51216, N'No pending ApprovalStep found for CurrentStepNo.', 1;

        IF @IsReviewOnly = 1 AND @Decision = N'Approved'
            THROW 51217, N'Current step is review-only; decision must be Reviewed or Rejected.', 1;

        IF @RequiredPermId IS NOT NULL
        BEGIN
            IF NOT EXISTS (
                SELECT 1
                FROM dbo.vw_UserPermissions AS up
                WHERE up.UserAccountId = @ActorUserId
                  AND up.PermissionId = @RequiredPermId
                  AND (@FactoryId IS NULL OR up.FactoryId = @FactoryId)
            )
                THROW 51218, N'Actor does not hold the required permission for this approval tier.', 1;
        END

        UPDATE dbo.ApprovalStep
        SET Decision    = @Decision,
            DecidedById = @ActorUserId,
            DecidedAt   = @Now,
            Comment     = @Comment,
            UpdatedAt   = @Now,
            UpdatedById = @ActorUserId
        WHERE Id = @StepId;

        IF @Decision = N'Rejected'
        BEGIN
            SET @NewStatusCode = N'Rejected';
        END
        ELSE
        BEGIN
            SELECT @NextStepNo = MIN(s.StepNo)
            FROM dbo.ApprovalStep AS s
            WHERE s.ApprovalRequestId = @ApprovalRequestId
              AND s.StepNo > @CurrentStepNo
              AND s.Decision = N'Pending'
              AND s.IsDeleted = 0;

            IF @NextStepNo IS NOT NULL
                SET @NewStatusCode = N'Pending';
            ELSE
                SET @NewStatusCode = N'Approved';
        END

        IF @NewStatusCode = N'Pending'
        BEGIN
            UPDATE dbo.ApprovalRequest
            SET CurrentStepNo = @NextStepNo,
                UpdatedAt     = @Now,
                UpdatedById   = @ActorUserId
            WHERE Id = @ApprovalRequestId;
        END
        ELSE
        BEGIN
            SELECT @FinalStatusId = sd.Id
            FROM dbo.StatusDefinition AS sd
            WHERE sd.DocumentTypeId = @StatusDocTypeId
              AND sd.Code = @NewStatusCode
              AND sd.IsDeleted = 0;

            IF @FinalStatusId IS NULL
                THROW 51219, N'Target ApprovalRequest status definition not found.', 1;

            UPDATE dbo.ApprovalRequest
            SET StatusId    = @FinalStatusId,
                DecidedAt   = @Now,
                UpdatedAt   = @Now,
                UpdatedById = @ActorUserId
            WHERE Id = @ApprovalRequestId;
        END

        IF @OwnTran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
