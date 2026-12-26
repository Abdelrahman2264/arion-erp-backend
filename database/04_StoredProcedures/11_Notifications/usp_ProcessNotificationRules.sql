-- =============================================================================
-- usp_ProcessNotificationRules
-- Module: 11_Notifications
-- Resolves active dbo.NotificationRule & dbo.NotificationRuleRecipient roles
-- for an EventType and queues Notification + NotificationDelivery records.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ProcessNotificationRules
    @EventTypeCode      NVARCHAR(100),
    @Title              NVARCHAR(200),
    @Body               NVARCHAR(MAX),
    @DocumentTypeCode   NVARCHAR(50)    = NULL,
    @RecordId           BIGINT          = NULL,
    @FactoryId          BIGINT          = NULL,
    @ActorUserId        BIGINT,
    @QueuedCount        INT             OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @QueuedCount = 0;

    DECLARE @EventTypeId BIGINT;
    SELECT @EventTypeId = Id FROM dbo.EventType WHERE Code = @EventTypeCode AND IsDeleted = 0;
    IF @EventTypeId IS NULL THROW 51971, N'EventType does not exist.', 1;

    DECLARE @RecipientId BIGINT, @Email NVARCHAR(254), @Channel NVARCHAR(15), @TemplateId BIGINT, @NotifId BIGINT;

    DECLARE RecCur CURSOR LOCAL FAST_FORWARD FOR
        SELECT DISTINCT ua.Id, ua.Email, nr.Channel, nr.TemplateId
        FROM dbo.NotificationRule AS nr
        INNER JOIN dbo.NotificationRuleRecipient AS nrr
            ON nrr.NotificationRuleId = nr.Id AND nrr.IsDeleted = 0
        INNER JOIN dbo.UserFactoryAccess AS ufa
            ON ufa.RoleId = nrr.RoleId
           AND ufa.IsDeleted = 0
           AND (@FactoryId IS NULL OR nr.FactoryScope = N'All' OR ufa.FactoryId = @FactoryId)
        INNER JOIN dbo.UserAccount AS ua
            ON ua.Id = ufa.UserAccountId AND ua.IsDeleted = 0 AND ua.IsActive = 1
        WHERE nr.EventTypeId = @EventTypeId
          AND nr.IsDeleted = 0
          AND nr.IsActive = 1;

    OPEN RecCur;
    FETCH NEXT FROM RecCur INTO @RecipientId, @Email, @Channel, @TemplateId;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC dbo.usp_CreateNotification
            @RecipientId      = @RecipientId,
            @EventTypeCode    = @EventTypeCode,
            @Title            = @Title,
            @Body             = @Body,
            @DocumentTypeCode = @DocumentTypeCode,
            @RecordId         = @RecordId,
            @FactoryId        = @FactoryId,
            @Channel          = @Channel,
            @RecipientAddress = @Email,
            @TemplateId       = @TemplateId,
            @ActorUserId      = @ActorUserId,
            @NotificationId   = @NotifId OUTPUT;

        SET @QueuedCount = @QueuedCount + 1;
        FETCH NEXT FROM RecCur INTO @RecipientId, @Email, @Channel, @TemplateId;
    END
    CLOSE RecCur; DEALLOCATE RecCur;
END;
GO
