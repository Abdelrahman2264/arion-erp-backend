-- =============================================================================
-- usp_ReserveProductionMaterials
-- Module: 06_Production
-- Reserves BOM component stock for a ProductionOrder in a target warehouse.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ReserveProductionMaterials
    @ProductionOrderId  BIGINT,
    @WarehouseId        BIGINT,
    @ActorUserId        BIGINT,
    @ReservedCount      INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @BomId BIGINT, @OrderQty DECIMAL(18,3);
    SET @ReservedCount = 0;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @BomId = po.BomId, @OrderQty = po.Quantity
        FROM dbo.ProductionOrder AS po
        WHERE po.Id = @ProductionOrderId AND po.IsDeleted = 0;

        IF @BomId IS NULL THROW 51631, N'ProductionOrder does not exist.', 1;

        DECLARE @ItemId BIGINT, @ReqQty DECIMAL(18,3), @ResId BIGINT;

        DECLARE BomCur CURSOR LOCAL FAST_FORWARD FOR
            SELECT bl.ComponentItemId, bl.QuantityPerUnit * @OrderQty
            FROM dbo.BomLine AS bl
            WHERE bl.BomId = @BomId AND bl.IsDeleted = 0
            ORDER BY bl.Id;

        OPEN BomCur;
        FETCH NEXT FROM BomCur INTO @ItemId, @ReqQty;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.usp_ReserveStock
                @ItemId        = @ItemId,
                @WarehouseId   = @WarehouseId,
                @Quantity      = @ReqQty,
                @ActorUserId   = @ActorUserId,
                @ReservationId = @ResId OUTPUT;

            SET @ReservedCount = @ReservedCount + 1;
            FETCH NEXT FROM BomCur INTO @ItemId, @ReqQty;
        END
        CLOSE BomCur; DEALLOCATE BomCur;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'BomCur') >= 0 BEGIN CLOSE BomCur; DEALLOCATE BomCur; END
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
