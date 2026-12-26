-- For an EXISTING database. Back it up first. Fresh installs use the edited table scripts.
-- Afterwards deploy: usp_PostStockMovement, usp_IssueProductionMaterials,
-- trg_JournalLine_..., vw_StockValuation.
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
GO
IF COL_LENGTH('dbo.CostLayer','WarehouseId') IS NULL ALTER TABLE dbo.CostLayer ADD WarehouseId BIGINT NULL;
IF COL_LENGTH('dbo.GoodsReceipt','PostedAt') IS NULL
    ALTER TABLE dbo.GoodsReceipt ADD PostedAt DATETIME2(3) NULL, PostedById BIGINT NULL;
GO
BEGIN TRANSACTION;
UPDATE cl SET WarehouseId = m.WarehouseId
FROM dbo.CostLayer AS cl JOIN dbo.StockMovement AS m ON m.Id = cl.SourceMovementId
WHERE cl.WarehouseId IS NULL;
ALTER TABLE dbo.CostLayer ALTER COLUMN WarehouseId BIGINT NOT NULL;
DROP INDEX IF EXISTS IX_CostLayer_StockBatch ON dbo.CostLayer;
ALTER TABLE dbo.CostLayer ALTER COLUMN StockBatchId BIGINT NULL;
CREATE INDEX IX_CostLayer_StockBatch ON dbo.CostLayer (StockBatchId);
IF OBJECT_ID('dbo.FK_CostLayer_WarehouseId') IS NULL
    ALTER TABLE dbo.CostLayer ADD CONSTRAINT FK_CostLayer_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CostLayer_Fifo')
    CREATE INDEX IX_CostLayer_Fifo ON dbo.CostLayer (ItemId, WarehouseId, StockBatchId, ReceivedAt, Id);
DROP INDEX IF EXISTS IX_Reservation_Requirement ON dbo.Reservation;
ALTER TABLE dbo.Reservation ALTER COLUMN MaterialRequirementId BIGINT NULL;
CREATE INDEX IX_Reservation_Requirement ON dbo.Reservation (MaterialRequirementId, StatusId);

-- Receipts that already have stock movements count as posted.
UPDATE gr SET PostedAt = x.At, PostedById = x.ById
FROM dbo.GoodsReceipt AS gr
CROSS APPLY (SELECT TOP (1) m.MovementAt AS At, m.CreatedById AS ById
             FROM dbo.StockMovement AS m
             WHERE m.SourceDocumentTypeId = gr.StatusDocumentTypeId AND m.SourceRecordId = gr.Id
             ORDER BY m.Id) AS x
WHERE gr.PostedAt IS NULL;
COMMIT;
GO
-- RECONCILE: every row returned here will block issues until corrected.
WITH bal AS (
    SELECT sb.ItemId, sb.WarehouseId, sb.StockBatchId, SUM(sb.Quantity) AS Qty
    FROM dbo.StockBalance AS sb
    JOIN dbo.StockStatus AS ss ON ss.Id = sb.StockStatusId AND ss.IsPhysicalStock = 1 AND ss.Code <> N'WIP'
    GROUP BY sb.ItemId, sb.WarehouseId, sb.StockBatchId),
lay AS (
    SELECT ItemId, WarehouseId, StockBatchId, SUM(RemainingQuantity) AS Qty
    FROM dbo.CostLayer GROUP BY ItemId, WarehouseId, StockBatchId)
SELECT COALESCE(b.ItemId, l.ItemId) AS ItemId, COALESCE(b.WarehouseId, l.WarehouseId) AS WarehouseId,
       COALESCE(b.StockBatchId, l.StockBatchId) AS StockBatchId,
       ISNULL(b.Qty, 0) AS BalanceQty, ISNULL(l.Qty, 0) AS LayerQty
FROM bal AS b
FULL JOIN lay AS l ON l.ItemId = b.ItemId AND l.WarehouseId = b.WarehouseId
                  AND ISNULL(l.StockBatchId, 0) = ISNULL(b.StockBatchId, 0)
WHERE ISNULL(b.Qty, 0) <> ISNULL(l.Qty, 0);
