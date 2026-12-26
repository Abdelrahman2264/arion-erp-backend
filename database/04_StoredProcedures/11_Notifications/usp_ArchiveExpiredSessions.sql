-- =============================================================================
-- usp_ArchiveExpiredSessions
-- Module: 11_Notifications
-- Atomically moves expired or revoked dbo.Session rows into dbo.SessionArchive.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ArchiveExpiredSessions
    @RetentionDays  INT = 0,
    @ArchivedCount  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Cutoff DATETIME2(3) = DATEADD(DAY, -@RetentionDays, SYSUTCDATETIME());
    DECLARE @Now DATETIME2(3) = SYSUTCDATETIME();
    DECLARE @OwnTran BIT = 0;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        DECLARE @ToArchive TABLE (Id BIGINT PRIMARY KEY);

        INSERT INTO @ToArchive (Id)
        SELECT s.Id
        FROM dbo.Session AS s WITH (UPDLOCK, HOLDLOCK)
        WHERE (s.ExpiresAt <= @Cutoff)
           OR (s.RevokedAt IS NOT NULL AND s.RevokedAt <= @Cutoff);

        INSERT INTO dbo.SessionArchive
            (UserAccountId, Platform, DeviceInfo, IpAddress, StartedAt, LastActivityAt,
             ExpiresAt, RevokedAt, RevokedReason, RevokedById, ArchivedAt)
        SELECT
            s.UserAccountId, s.Platform, s.DeviceInfo, s.IpAddress, s.StartedAt, s.LastActivityAt,
            s.ExpiresAt, s.RevokedAt, s.RevokedReason, s.RevokedById, @Now
        FROM dbo.Session AS s
        INNER JOIN @ToArchive AS a ON a.Id = s.Id;

        DELETE s
        FROM dbo.Session AS s
        INNER JOIN @ToArchive AS a ON a.Id = s.Id;

        SET @ArchivedCount = @@ROWCOUNT;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
