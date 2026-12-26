-- =============================================================================
-- usp_ChangeDocumentStatus
-- Module: 01_System
-- Validates a status transition against dbo.StatusTransition and writes an
-- immutable audit entry to dbo.StatusHistoryEntry.
-- Note: The caller updates the specific document table's StatusId within the
--       same transaction (avoiding dynamic SQL over 68+ document tables).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ChangeDocumentStatus
    @DocumentTypeCode       NVARCHAR(50),
    @RecordId               BIGINT,
    @FromStatusCode         NVARCHAR(40),
    @ToStatusCode           NVARCHAR(40),
    @ActorUserId            BIGINT,
    @FactoryId              BIGINT          = NULL,
    @Reason                 NVARCHAR(500)   = NULL,
    @SourceEventTypeCode    NVARCHAR(100)   = NULL,
    @ToStatusId             BIGINT          OUTPUT,
    @StatusHistoryEntryId   BIGINT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @RecordId IS NULL OR @RecordId <= 0
        THROW 51101, N'Valid RecordId is required.', 1;

    IF @ActorUserId IS NULL OR @ActorUserId <= 0
        THROW 51102, N'Valid ActorUserId is required.', 1;

    IF @FromStatusCode = @ToStatusCode
        THROW 51103, N'Self-transitions are not permitted.', 1;

    DECLARE @DocumentTypeId BIGINT;
    SELECT @DocumentTypeId = dt.Id
    FROM dbo.DocumentType AS dt
    WHERE dt.Code = @DocumentTypeCode
      AND dt.IsDeleted = 0
      AND dt.IsActive = 1
      AND dt.HasStatusLifecycle = 1;

    IF @DocumentTypeId IS NULL
        THROW 51104, N'DocumentType does not exist, is inactive, or has no status lifecycle.', 1;

    DECLARE @FromStatusId BIGINT;
    SELECT @FromStatusId = sd.Id
    FROM dbo.StatusDefinition AS sd
    WHERE sd.DocumentTypeId = @DocumentTypeId
      AND sd.Code = @FromStatusCode
      AND sd.IsDeleted = 0
      AND sd.IsActive = 1;

    IF @FromStatusId IS NULL
        THROW 51105, N'FromStatusCode does not exist for this DocumentType.', 1;

    SELECT @ToStatusId = sd.Id
    FROM dbo.StatusDefinition AS sd
    WHERE sd.DocumentTypeId = @DocumentTypeId
      AND sd.Code = @ToStatusCode
      AND sd.IsDeleted = 0
      AND sd.IsActive = 1;

    IF @ToStatusId IS NULL
        THROW 51106, N'ToStatusCode does not exist for this DocumentType.', 1;

    DECLARE @RequiresReason BIT;
    DECLARE @RequiredPermissionId BIGINT;
    DECLARE @ApprovalTypeId BIGINT;

    SELECT
        @RequiresReason       = st.RequiresReason,
        @RequiredPermissionId = st.RequiredPermissionId,
        @ApprovalTypeId       = st.ApprovalTypeId
    FROM dbo.StatusTransition AS st
    WHERE st.DocumentTypeId = @DocumentTypeId
      AND st.FromStatusId = @FromStatusId
      AND st.ToStatusId = @ToStatusId
      AND st.IsDeleted = 0
      AND st.IsActive = 1;

    IF @RequiresReason IS NULL
        THROW 51107, N'Transition is not allowed by dbo.StatusTransition.', 1;

    IF @RequiresReason = 1 AND (@Reason IS NULL OR LEN(LTRIM(RTRIM(@Reason))) = 0)
        THROW 51108, N'A reason is required for this status transition.', 1;

    -- Optional permission gate (active once StatusTransition.RequiredPermissionId is populated)
    IF @RequiredPermissionId IS NOT NULL
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.vw_UserPermissions AS up
            WHERE up.UserAccountId = @ActorUserId
              AND up.PermissionId = @RequiredPermissionId
              AND (@FactoryId IS NULL OR up.FactoryId = @FactoryId)
        )
            THROW 51109, N'Actor does not hold the required permission for this transition.', 1;
    END

    -- Optional approval gate (active once StatusTransition.ApprovalTypeId is populated)
    IF @ApprovalTypeId IS NOT NULL
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.ApprovalRequest AS ar
            INNER JOIN dbo.StatusDefinition AS sd
                ON sd.Id = ar.StatusId
               AND sd.Code = N'Approved'
               AND sd.IsDeleted = 0
            WHERE ar.ApprovalTypeId = @ApprovalTypeId
              AND ar.DocumentTypeId = @DocumentTypeId
              AND ar.SubjectRecordId = @RecordId
              AND ar.IsDeleted = 0
        )
            THROW 51110, N'An approved ApprovalRequest is required before executing this transition.', 1;
    END

    DECLARE @SourceEventTypeId BIGINT = NULL;
    IF @SourceEventTypeCode IS NOT NULL
    BEGIN
        SELECT @SourceEventTypeId = et.Id
        FROM dbo.EventType AS et
        WHERE et.Code = @SourceEventTypeCode
          AND et.IsDeleted = 0;
    END

    DECLARE @OwnTran BIT = 0;
    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        INSERT INTO dbo.StatusHistoryEntry
            (DocumentTypeId, RecordId, FromStatusId, ToStatusId, ChangedAt, Reason, SourceEventTypeId, FactoryId, CreatedById)
        VALUES
            (@DocumentTypeId, @RecordId, @FromStatusId, @ToStatusId, SYSUTCDATETIME(), @Reason, @SourceEventTypeId, @FactoryId, @ActorUserId);

        SET @StatusHistoryEntryId = SCOPE_IDENTITY();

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
