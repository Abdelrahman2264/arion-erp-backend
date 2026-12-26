-- =============================================================================
-- usp_RecordInspectionResult
-- Module: 07_QualityControl
-- Completes a QC dbo.Inspection with OverallResult (Pass/Fail/Partial).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RecordInspectionResult
    @InspectionId   BIGINT,
    @OverallResult  NVARCHAR(10),   -- 'Pass', 'Fail', 'Partial'
    @Notes          NVARCHAR(1000) = NULL,
    @ActorUserId    BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @OverallResult NOT IN (N'Pass', N'Fail', N'Partial')
        THROW 51701, N'OverallResult must be Pass, Fail, or Partial.', 1;

    DECLARE @OwnTran BIT = 0, @FacId BIGINT, @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @FacId = i.FactoryId, @CurrentCode = sd.Code
        FROM dbo.Inspection AS i WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = i.StatusId AND sd.IsDeleted = 0
        WHERE i.Id = @InspectionId AND i.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51702, N'Inspection does not exist.', 1;

        IF @CurrentCode = N'Pending'
        BEGIN
            EXEC dbo.usp_ChangeDocumentStatus
                @DocumentTypeCode     = N'Inspection',
                @RecordId             = @InspectionId,
                @FromStatusCode       = N'Pending',
                @ToStatusCode         = N'InProgress',
                @ActorUserId          = @ActorUserId,
                @FactoryId            = @FacId,
                @ToStatusId           = @ToStatusId OUTPUT,
                @StatusHistoryEntryId = @HistId OUTPUT;
            SET @CurrentCode = N'InProgress';
        END

        IF @CurrentCode <> N'InProgress'
            THROW 51703, N'Inspection must be Pending or InProgress to record result.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'Inspection',
            @RecordId             = @InspectionId,
            @FromStatusCode       = N'InProgress',
            @ToStatusCode         = N'Completed',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FacId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.Inspection
        SET OverallResult = @OverallResult,
            Notes         = ISNULL(@Notes, Notes),
            CompletedAt   = SYSUTCDATETIME(),
            StatusId      = @ToStatusId,
            UpdatedAt     = SYSUTCDATETIME(),
            UpdatedById   = @ActorUserId
        WHERE Id = @InspectionId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
