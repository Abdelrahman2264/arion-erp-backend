-- =============================================================================
-- usp_CreateNotification
-- Module: 11_Notifications
-- Creates a dbo.Notification and optionally queues a dbo.NotificationDelivery.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateNotification
    @RecipientId        BIGINT,
    @EventTypeCode      NVARCHAR(100),
    @Title              NVARCHAR(200),
    @Body               NVARCHAR(MAX),
    @Severity           NVARCHAR(15)    = N'Info',
    @DocumentTypeCode   NVARCHAR(50)    = NULL,
    @RecordId           BIGINT          = NULL,
    @FactoryId          BIGINT          = NULL,
    @Channel            NVARCHAR(15)    = NULL,   -- 'InApp' or 'Email'
    @RecipientAddress   NVARCHAR(254)   = NULL,
    @TemplateId         BIGINT          = NULL,
    @ActorUserId        BIGINT,
    @NotificationId     BIGINT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EventTypeId BIGINT, @DocTypeId BIGINT = NULL;
    SELECT @EventTypeId = Id FROM dbo.EventType WHERE Code = @EventTypeCode AND IsDeleted = 0;
    IF @EventTypeId IS NULL THROW 51961, N'EventType does not exist.', 1;

    IF @DocumentTypeCode IS NOT NULL
        SELECT @DocTypeId = Id FROM dbo.DocumentType WHERE Code = @DocumentTypeCode AND IsDeleted = 0;

    DECLARE @OwnTran BIT = 0;
    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        INSERT INTO dbo.Notification
            (RecipientId, EventTypeId, DocumentTypeId, RecordId, FactoryId,
             Title, Body, Severity, IsRead, CreatedById)
        VALUES
            (@RecipientId, @EventTypeId, @DocTypeId, @RecordId, @FactoryId,
             @Title, @Body, @Severity, 0, @ActorUserId);

        SET @NotificationId = SCOPE_IDENTITY();

        IF @Channel IS NOT NULL
        BEGIN
            DECLARE @NdDocTypeId BIGINT, @PendingStatusId BIGINT;
            SELECT @NdDocTypeId = dt.Id, @PendingStatusId = sd.Id
            FROM dbo.DocumentType AS dt
            INNER JOIN dbo.StatusDefinition AS sd
                ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Pending' AND sd.IsDeleted = 0
            WHERE dt.Code = N'NotificationDelivery' AND dt.IsDeleted = 0;

            INSERT INTO dbo.NotificationDelivery
                (NotificationId, Channel, RecipientAddress, TemplateId,
                 StatusDocumentTypeId, StatusId, AttemptCount, NextAttemptAt)
            VALUES
                (@NotificationId, @Channel, @RecipientAddress, @TemplateId,
                 @NdDocTypeId, @PendingStatusId, 0, SYSUTCDATETIME());
        END

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
