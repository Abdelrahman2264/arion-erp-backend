-- =============================================================================
-- usp_RecordAuditEvent
-- Module: 11_Notifications
-- Appends an immutable entry to dbo.AuditLogEntry (SEC-008 / NFR-019).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RecordAuditEvent
    @EventTypeCode          NVARCHAR(100),
    @ActorUserId            BIGINT,
    @Outcome                NVARCHAR(7)     = N'Success',
    @DocumentTypeCode       NVARCHAR(50)    = NULL,
    @RecordId               BIGINT          = NULL,
    @TargetUserAccountId    BIGINT          = NULL,
    @FactoryId              BIGINT          = NULL,
    @SessionId              BIGINT          = NULL,
    @Platform               NVARCHAR(10)    = N'Web',
    @IpAddress              NVARCHAR(45)    = NULL,
    @Summary                NVARCHAR(500)   = NULL,
    @AuditLogEntryId        BIGINT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EventTypeId BIGINT, @DocTypeId BIGINT = NULL;
    SELECT @EventTypeId = Id FROM dbo.EventType WHERE Code = @EventTypeCode AND IsDeleted = 0;
    IF @EventTypeId IS NULL THROW 51981, N'EventType does not exist.', 1;

    IF @DocumentTypeCode IS NOT NULL
        SELECT @DocTypeId = Id FROM dbo.DocumentType WHERE Code = @DocumentTypeCode AND IsDeleted = 0;

    INSERT INTO dbo.AuditLogEntry
        (OccurredAt, EventTypeId, DocumentTypeId, RecordId, TargetUserAccountId,
         FactoryId, SessionId, Platform, IpAddress, Outcome, Summary, CreatedById)
    VALUES
        (SYSUTCDATETIME(), @EventTypeId, @DocTypeId, @RecordId, @TargetUserAccountId,
         @FactoryId, @SessionId, @Platform, @IpAddress, @Outcome, @Summary, @ActorUserId);

    SET @AuditLogEntryId = SCOPE_IDENTITY();
END;
GO
