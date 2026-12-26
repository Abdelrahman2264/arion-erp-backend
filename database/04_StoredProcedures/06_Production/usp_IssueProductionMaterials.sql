-- =============================================================================
-- usp_IssueProductionMaterials
-- Module: 06_Production
-- Posts a Draft dbo.StockIssue for production: moves stock Available -> WIP,
-- updates StockIssueLine.StockMovementId and transitions ProductionOrder
-- Released -> InProgress if needed.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IssueProductionMaterials
    @StockIssueId   BIGINT,
    @ActorUserId    BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    DECLARE @PoId BIGINT, @WhId BIGINT, @FacId BIGINT, @DocTypeId BIGINT;
    DECLARE @IssueStatus NVARCHAR(40), @PoStatus NVARCHAR(40);
    DECLARE @AvailId BIGINT, @WipId BIGINT;
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT
            @PoId        = si.ProductionOrderId,
            @WhId        = si.WarehouseId,
            @FacId       = si.FactoryId,
            @DocTypeId   = si.StatusDocumentTypeId,
            @IssueStatus = sd.Code
        FROM dbo.StockIssue AS si WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = si.StatusId AND sd.IsDeleted = 0
        WHERE si.Id = @StockIssueId AND si.IsDeleted = 0;

        IF @IssueStatus IS NULL THROW 51641, N'StockIssue does not exist.', 1;
        IF @IssueStatus <> N'Draft' THROW 51642, N'Only Draft StockIssue documents can be posted.', 1;

        SELECT @AvailId = Id FROM dbo.StockStatus WHERE Code = N'Available' AND IsDeleted = 0;
        SELECT @WipId   = Id FROM dbo.StockStatus WHERE Code = N'WIP'       AND IsDeleted = 0;

        DECLARE @LineId BIGINT, @ItemId BIGINT, @BatchId BIGINT, @Qty DECIMAL(18,3);
        DECLARE @MvId BIGINT, @EffCost DECIMAL(18,4);

        -- Consume the reservations referenced by the issue lines before the stock leaves.

        IF EXISTS (SELECT 1 FROM dbo.StockIssueLine AS l

                   JOIN dbo.Reservation AS r ON r.Id = l.ReservationId

                   JOIN dbo.vw_StatusLookup AS s ON s.StatusId = r.StatusId

                   WHERE l.StockIssueId = @StockIssueId AND l.IsDeleted = 0

                     AND (s.StatusCode <> N'Active' OR r.ItemId <> l.ItemId OR r.WarehouseId <> @WhId))

            THROW 51643, N'A referenced reservation is not Active or does not match the issue line.', 1;


        ;WITH used AS (

            SELECT ReservationId, SUM(Quantity) AS Qty, MAX(Id) AS LineId

            FROM dbo.StockIssueLine

            WHERE StockIssueId = @StockIssueId AND IsDeleted = 0 AND ReservationId IS NOT NULL

            GROUP BY ReservationId)

        UPDATE r

        SET Quantity = CASE WHEN r.Quantity > u.Qty THEN r.Quantity - u.Qty ELSE r.Quantity END,

            StatusId = CASE WHEN r.Quantity > u.Qty THEN r.StatusId ELSE c.Id END,

            ConsumedByIssueLineId = u.LineId,

            UpdatedAt = SYSUTCDATETIME(), UpdatedById = @ActorUserId

        FROM dbo.Reservation AS r

        JOIN used AS u ON u.ReservationId = r.Id

        JOIN dbo.StatusDefinition AS c

          ON c.DocumentTypeId = r.StatusDocumentTypeId AND c.Code = N'Consumed' AND c.IsDeleted = 0;


        DECLARE IssCur CURSOR LOCAL FAST_FORWARD FOR
            SELECT Id, ItemId, StockBatchId, Quantity
            FROM dbo.StockIssueLine
            WHERE StockIssueId = @StockIssueId AND IsDeleted = 0 AND Quantity > 0;

        OPEN IssCur;
        FETCH NEXT FROM IssCur INTO @LineId, @ItemId, @BatchId, @Qty;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.usp_PostStockMovement
                @ItemId                = @ItemId,
                @WarehouseId           = @WhId,
                @StockBatchId          = @BatchId,
                @FromStockStatusId     = @AvailId,
                @ToStockStatusId       = @WipId,
                @MovementType          = N'ProductionIssue',
                @Quantity              = @Qty,
                @SourceDocumentTypeId  = @DocTypeId,
                @SourceRecordId        = @StockIssueId,
                @ActorUserId           = @ActorUserId,
                @StockMovementId       = @MvId OUTPUT,
                @EffectiveUnitCostBase = @EffCost OUTPUT;

            UPDATE dbo.StockIssueLine
            SET StockMovementId = @MvId,
                UnitCostBase    = @EffCost,
                UpdatedAt       = SYSUTCDATETIME(),
                UpdatedById     = @ActorUserId
            WHERE Id = @LineId;

            FETCH NEXT FROM IssCur INTO @LineId, @ItemId, @BatchId, @Qty;
        END
        CLOSE IssCur; DEALLOCATE IssCur;

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'StockIssue',
            @RecordId             = @StockIssueId,
            @FromStatusCode       = N'Draft',
            @ToStatusCode         = N'Posted',
            @ActorUserId          = @ActorUserId,
            @FactoryId            = @FacId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE dbo.StockIssue
        SET StatusId    = @ToStatusId,
            PostedAt    = SYSUTCDATETIME(),
            PostedById  = @ActorUserId,
            UpdatedAt   = SYSUTCDATETIME(),
            UpdatedById = @ActorUserId
        WHERE Id = @StockIssueId;

        IF @PoId IS NOT NULL
        BEGIN
            SELECT @PoStatus = sd.Code
            FROM dbo.ProductionOrder AS po WITH (UPDLOCK, HOLDLOCK)
            INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = po.StatusId AND sd.IsDeleted = 0
            WHERE po.Id = @PoId AND po.IsDeleted = 0;

            IF @PoStatus = N'Released'
            BEGIN
                EXEC dbo.usp_ChangeDocumentStatus
                    @DocumentTypeCode     = N'ProductionOrder',
                    @RecordId             = @PoId,
                    @FromStatusCode       = N'Released',
                    @ToStatusCode         = N'InProgress',
                    @ActorUserId          = @ActorUserId,
                    @FactoryId            = @FacId,
                    @ToStatusId           = @ToStatusId OUTPUT,
                    @StatusHistoryEntryId = @HistId OUTPUT;

                UPDATE dbo.ProductionOrder
                SET StatusId      = @ToStatusId,
                    ActualStartAt = ISNULL(ActualStartAt, SYSUTCDATETIME()),
                    UpdatedAt     = SYSUTCDATETIME(),
                    UpdatedById   = @ActorUserId
                WHERE Id = @PoId;
            END
        END

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'IssCur') >= 0 BEGIN CLOSE IssCur; DEALLOCATE IssCur; END
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
