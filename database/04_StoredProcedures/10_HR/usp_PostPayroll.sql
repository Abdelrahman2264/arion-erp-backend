-- =============================================================================
-- usp_PostPayroll
-- Module: 10_HR
-- Transitions an Approved dbo.PayrollRun to Posted (HR-021).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostPayroll
    @PayrollRunId   BIGINT,
    @JournalEntryId BIGINT = NULL,
    @ActorUserId    BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @CurrentCode NVARCHAR(40), @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @CurrentCode = sd.Code
        FROM dbo.PayrollRun AS pr WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = pr.StatusId AND sd.IsDeleted = 0
        WHERE pr.Id = @PayrollRunId AND pr.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51841, N'PayrollRun does not exist.', 1;
        IF @CurrentCode <> N'Approved' THROW 51842, N'Only Approved PayrollRuns can be posted.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'PayrollRun',
            @RecordId             = @PayrollRunId,
            @FromStatusCode       = N'Approved',
            @ToStatusCode         = N'Posted',
            @ActorUserId          = @ActorUserId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.PayrollRun
        SET StatusId       = @ToStatusId,
            PostedAt       = SYSUTCDATETIME(),
            JournalEntryId = ISNULL(@JournalEntryId, JournalEntryId),
            UpdatedAt      = SYSUTCDATETIME(),
            UpdatedById    = @ActorUserId
        WHERE Id = @PayrollRunId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
