-- =============================================================================
-- usp_ReleaseStockReservation
-- Module: 03_Inventory
-- Transitions an Active dbo.Reservation to Released and logs StatusHistoryEntry.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ReleaseStockReservation
    @ReservationId  BIGINT,
    @ActorUserId    BIGINT,
    @Reason         NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    DECLARE @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT;
    DECLARE @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        SELECT @CurrentCode = sd.Code
        FROM dbo.Reservation AS r WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd
            ON sd.Id = r.StatusId AND sd.IsDeleted = 0
        WHERE r.Id = @ReservationId AND r.IsDeleted = 0;

        IF @CurrentCode IS NULL
            THROW 51331, N'Reservation does not exist.', 1;

        IF @CurrentCode <> N'Active'
            THROW 51332, N'Only Active reservations can be released.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'Reservation',
            @RecordId             = @ReservationId,
            @FromStatusCode       = N'Active',
            @ToStatusCode         = N'Released',
            @ActorUserId          = @ActorUserId,
            @Reason               = @Reason,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.Reservation
        SET StatusId    = @ToStatusId,
            ReleasedAt  = SYSUTCDATETIME(),
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @ReservationId;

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
