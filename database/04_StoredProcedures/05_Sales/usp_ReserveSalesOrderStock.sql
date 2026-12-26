-- =============================================================================
-- usp_ReserveSalesOrderStock
-- Module: 05_Sales
-- Reserves available finished-goods stock for each line on a SalesOrder.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ReserveSalesOrderStock
    @SalesOrderId   BIGINT,
    @WarehouseId    BIGINT,
    @ActorUserId    BIGINT,
    @ReservedCount  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    SET @ReservedCount = 0;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        IF NOT EXISTS (SELECT 1 FROM dbo.SalesOrder WHERE Id = @SalesOrderId AND IsDeleted = 0)
            THROW 51541, N'SalesOrder does not exist.', 1;

        DECLARE @ItemId BIGINT, @Qty DECIMAL(18,3), @ResId BIGINT;

        DECLARE SoCur CURSOR LOCAL FAST_FORWARD FOR
            SELECT pm.ItemId, sol.Quantity
            FROM dbo.SalesOrderLine AS sol
            INNER JOIN dbo.ProductModel AS pm ON pm.Id = sol.ProductModelId AND pm.IsDeleted = 0
            WHERE sol.SalesOrderId = @SalesOrderId AND sol.IsDeleted = 0
            ORDER BY sol.Id;

        OPEN SoCur;
        FETCH NEXT FROM SoCur INTO @ItemId, @Qty;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.usp_ReserveStock
                @ItemId        = @ItemId,
                @WarehouseId   = @WarehouseId,
                @Quantity      = @Qty,
                @ActorUserId   = @ActorUserId,
                @ReservationId = @ResId OUTPUT;

            SET @ReservedCount = @ReservedCount + 1;
            FETCH NEXT FROM SoCur INTO @ItemId, @Qty;
        END
        CLOSE SoCur; DEALLOCATE SoCur;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'SoCur') >= 0 BEGIN CLOSE SoCur; DEALLOCATE SoCur; END
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
