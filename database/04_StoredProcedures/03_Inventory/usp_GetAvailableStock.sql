-- =============================================================================
-- usp_GetAvailableStock
-- Module: 03_Inventory
-- Returns OnHand, Reserved, and Available quantities for an Item / Warehouse.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetAvailableStock
    @ItemId             BIGINT,
    @WarehouseId        BIGINT        = NULL,
    @AvailableQuantity  DECIMAL(18,3) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @ItemId IS NULL OR @ItemId <= 0
        THROW 51311, N'Valid ItemId is required.', 1;

    SELECT
        av.ItemId,
        av.ItemCode,
        av.ItemName,
        av.WarehouseId,
        av.WarehouseCode,
        av.WarehouseName,
        av.OnHandQuantity,
        av.ReservedQuantity,
        av.AvailableQuantity
    FROM dbo.vw_StockAvailability AS av
    WHERE av.ItemId = @ItemId
      AND (@WarehouseId IS NULL OR av.WarehouseId = @WarehouseId);

    SELECT @AvailableQuantity = ISNULL(SUM(av.AvailableQuantity), 0)
    FROM dbo.vw_StockAvailability AS av
    WHERE av.ItemId = @ItemId
      AND (@WarehouseId IS NULL OR av.WarehouseId = @WarehouseId);
END;
GO
