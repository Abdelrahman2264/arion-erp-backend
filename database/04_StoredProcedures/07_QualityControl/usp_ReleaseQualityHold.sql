-- =============================================================================
-- usp_ReleaseQualityHold
-- Module: 07_QualityControl
-- Moves inspected stock from QualityHold to Available via usp_PostStockMovement.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ReleaseQualityHold
    @ItemId             BIGINT,
    @WarehouseId        BIGINT,
    @StorageLocationId  BIGINT        = NULL,
    @StockBatchId       BIGINT        = NULL,
    @Quantity           DECIMAL(18,3),
    @InspectionId       BIGINT        = NULL,
    @ActorUserId        BIGINT,
    @StockMovementId    BIGINT        OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @QhId BIGINT, @AvailId BIGINT, @DocTypeId BIGINT, @EffCost DECIMAL(18,4);
    SELECT @QhId      = Id FROM dbo.StockStatus WHERE Code = N'QualityHold' AND IsDeleted = 0;
    SELECT @AvailId   = Id FROM dbo.StockStatus WHERE Code = N'Available'   AND IsDeleted = 0;
    SELECT @DocTypeId = Id FROM dbo.DocumentType WHERE Code = N'Inspection' AND IsDeleted = 0;

    EXEC dbo.usp_PostStockMovement
        @ItemId                = @ItemId,
        @WarehouseId           = @WarehouseId,
        @StorageLocationId     = @StorageLocationId,
        @StockBatchId          = @StockBatchId,
        @FromStockStatusId     = @QhId,
        @ToStockStatusId       = @AvailId,
        @MovementType          = N'QualityRelease',
        @Quantity              = @Quantity,
        @SourceDocumentTypeId  = @DocTypeId,
        @SourceRecordId        = @InspectionId,
        @ActorUserId           = @ActorUserId,
        @StockMovementId       = @StockMovementId OUTPUT,
        @EffectiveUnitCostBase = @EffCost OUTPUT;
END;
GO
