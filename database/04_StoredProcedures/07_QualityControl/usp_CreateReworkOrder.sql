-- =============================================================================
-- usp_CreateReworkOrder
-- Module: 07_QualityControl
-- Starts a new dbo.ReworkCycle for a Unit, enforcing optional max rework limit
-- and incrementing dbo.Unit.ReworkCount atomically.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateReworkOrder
    @UnitId                 BIGINT,
    @AssemblyIssueId        BIGINT  = NULL,
    @NonConformanceReportId BIGINT  = NULL,
    @MaxReworkCycles        INT     = 3,
    @ActorUserId            BIGINT,
    @ReworkCycleId          BIGINT  OUTPUT,
    @CycleNo                INT     OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @CurrentReworks INT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @CurrentReworks = u.ReworkCount
        FROM dbo.Unit AS u WITH (UPDLOCK, HOLDLOCK)
        WHERE u.Id = @UnitId AND u.IsDeleted = 0;

        IF @CurrentReworks IS NULL THROW 51741, N'Unit does not exist.', 1;

        IF @MaxReworkCycles IS NOT NULL AND @CurrentReworks >= @MaxReworkCycles
            THROW 51742, N'Maximum rework cycles reached; unit must be scrapped (QC-010).', 1;

        SET @CycleNo = @CurrentReworks + 1;

        INSERT INTO dbo.ReworkCycle
            (UnitId, CycleNo, AssemblyIssueId, NonConformanceReportId, StartedAt, Result, CreatedById)
        VALUES
            (@UnitId, @CycleNo, @AssemblyIssueId, @NonConformanceReportId, SYSUTCDATETIME(), N'InProgress', @ActorUserId);

        SET @ReworkCycleId = SCOPE_IDENTITY();

        UPDATE dbo.Unit
        SET ReworkCount = @CycleNo,
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @UnitId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
