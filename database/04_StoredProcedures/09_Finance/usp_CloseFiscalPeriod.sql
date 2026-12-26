-- =============================================================================
-- usp_CloseFiscalPeriod
-- Module: 09_Finance
-- Closes an Open or Reopened dbo.FiscalPeriod (FIN-020 / FIN-026).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CloseFiscalPeriod
    @FiscalPeriodId BIGINT,
    @ActorUserId    BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @CurrentCode NVARCHAR(40), @ToStatusId BIGINT, @HistId BIGINT, @Now DATETIME2(3) = SYSUTCDATETIME();

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @CurrentCode = sd.Code
        FROM dbo.FiscalPeriod AS fp WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = fp.StatusId AND sd.IsDeleted = 0
        WHERE fp.Id = @FiscalPeriodId AND fp.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51951, N'FiscalPeriod does not exist.', 1;
        IF @CurrentCode NOT IN (N'Open', N'Reopened')
            THROW 51952, N'Only Open or Reopened FiscalPeriods can be closed.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'FiscalPeriod',
            @RecordId             = @FiscalPeriodId,
            @FromStatusCode       = @CurrentCode,
            @ToStatusCode         = N'Closed',
            @ActorUserId          = @ActorUserId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.FiscalPeriod
        SET StatusId    = @ToStatusId,
            ClosedAt    = @Now,
            ClosedById  = @ActorUserId,
            UpdatedAt   = @Now,
            UpdatedById = @ActorUserId
        WHERE Id = @FiscalPeriodId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
