-- =============================================================================
-- usp_ReleaseProductionOrder
-- Module: 06_Production
-- Releases a Planned dbo.ProductionOrder (Planned -> Released).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ReleaseProductionOrder
    @ProductionOrderId  BIGINT,
    @ActorUserId        BIGINT,
    @Reason             NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @FacId BIGINT, @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @FacId = po.FactoryId, @CurrentCode = sd.Code
        FROM dbo.ProductionOrder AS po WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = po.StatusId AND sd.IsDeleted = 0
        WHERE po.Id = @ProductionOrderId AND po.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51611, N'ProductionOrder does not exist.', 1;
        IF @CurrentCode <> N'Planned' THROW 51612, N'Only Planned ProductionOrders can be released.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'ProductionOrder',
            @RecordId             = @ProductionOrderId,
            @FromStatusCode       = N'Planned',
            @ToStatusCode         = N'Released',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FacId,
            @Reason               = @Reason,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.ProductionOrder
        SET StatusId     = @ToStatusId,
            ReleasedAt   = SYSUTCDATETIME(),
            ReleasedById = @ActorUserId,
            UpdatedAt    = SYSUTCDATETIME(),
            UpdatedById  = @ActorUserId
        WHERE Id = @ProductionOrderId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
