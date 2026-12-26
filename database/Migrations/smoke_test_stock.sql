-- Run on a TEST database after upgrading. Everything is rolled back.
SET NOCOUNT ON;
DECLARE @Item BIGINT, @Wh BIGINT, @User BIGINT = 1, @Avail BIGINT, @Wip BIGINT, @Doc BIGINT, @Mv BIGINT, @Cost DECIMAL(18,4);
-- an item/warehouse with no stock or layers, so the expected numbers are exact
SELECT TOP (1) @Item = i.Id, @Wh = w.Id FROM dbo.Item i CROSS JOIN dbo.Warehouse w
WHERE i.IsDeleted = 0 AND w.IsDeleted = 0
  AND NOT EXISTS (SELECT 1 FROM dbo.StockBalance b WHERE b.ItemId = i.Id AND b.WarehouseId = w.Id)
  AND NOT EXISTS (SELECT 1 FROM dbo.CostLayer c WHERE c.ItemId = i.Id AND c.WarehouseId = w.Id);
SELECT @Avail = Id FROM dbo.StockStatus WHERE Code = N'Available';
SELECT @Wip = Id FROM dbo.StockStatus WHERE Code = N'WIP';
SELECT @Doc = Id FROM dbo.DocumentType WHERE Code = N'StockIssue';
IF @Item IS NULL THROW 59100, N'Need an item and warehouse without stock.', 1;
BEGIN TRANSACTION;
EXEC dbo.usp_PostStockMovement @ItemId=@Item, @WarehouseId=@Wh, @ToStockStatusId=@Avail, @MovementType=N'Receipt',
     @Quantity=10, @UnitCostBase=5, @SourceDocumentTypeId=@Doc, @SourceRecordId=1, @ActorUserId=@User,
     @StockMovementId=@Mv OUTPUT, @EffectiveUnitCostBase=@Cost OUTPUT;
EXEC dbo.usp_PostStockMovement @ItemId=@Item, @WarehouseId=@Wh, @FromStockStatusId=@Avail, @ToStockStatusId=@Wip,
     @MovementType=N'ProductionIssue', @Quantity=4, @SourceDocumentTypeId=@Doc, @SourceRecordId=1, @ActorUserId=@User,
     @StockMovementId=@Mv OUTPUT, @EffectiveUnitCostBase=@Cost OUTPUT;
IF @Cost <> 5 THROW 59101, N'FAIL: issue cost should be 5.', 1;
IF (SELECT SUM(RemainingQuantity) FROM dbo.CostLayer WHERE ItemId=@Item AND WarehouseId=@Wh) <> 6
    THROW 59102, N'FAIL: 6 units should remain in cost layers.', 1;
ROLLBACK;
PRINT 'PASS: FIFO per warehouse.';
