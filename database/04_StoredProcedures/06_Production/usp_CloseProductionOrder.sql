-- =============================================================================
-- usp_CloseProductionOrder
-- Module: 06_Production
-- Completes an InProgress dbo.ProductionOrder and computes ActualDurationDays.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CloseProductionOrder
    @ProductionOrderId  BIGINT,
    @ActorUserId        BIGINT,
    @Reason             NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @FacId BIGINT, @StartAt DATETIME2(3), @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT, @Now DATETIME2(3) = SYSUTCDATETIME();

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @FacId = po.FactoryId, @StartAt = po.ActualStartAt, @CurrentCode = sd.Code
        FROM dbo.ProductionOrder AS po WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = po.StatusId AND sd.IsDeleted = 0
        WHERE po.Id = @ProductionOrderId AND po.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51661, N'ProductionOrder does not exist.', 1;
        IF @CurrentCode <> N'InProgress' THROW 51662, N'Only InProgress ProductionOrders can be completed.', 1;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'ProductionOrder',
            @RecordId             = @ProductionOrderId,
            @FromStatusCode       = N'InProgress',
            @ToStatusCode         = N'Completed',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FacId,
            @Reason               = @Reason,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.ProductionOrder
        SET StatusId           = @ToStatusId,
            ActualEndAt        = @Now,
            ActualDurationDays = CASE WHEN @StartAt IS NOT NULL THEN DATEDIFF(DAY, @StartAt, @Now) ELSE NULL END,
            UpdatedAt          = @Now,
            UpdatedById        = @ActorUserId
        WHERE Id = @ProductionOrderId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
