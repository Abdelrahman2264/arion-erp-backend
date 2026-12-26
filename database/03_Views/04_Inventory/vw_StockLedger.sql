SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_StockLedger
AS
SELECT
    sm.Id                   AS StockMovementId,
    sm.MovementAt,
    sm.MovementType,
    sm.ItemId,
    i.ItemCode,
    i.Name                  AS ItemName,
    sm.StockBatchId,
    b.BatchNumber,
    sm.WarehouseId,
    w.Code                  AS WarehouseCode,
    sm.StorageLocationId,
    sl.Code                 AS StorageLocationCode,
    fss.Code                AS FromStockStatusCode,
    tss.Code                AS ToStockStatusCode,
    sm.Quantity,
    sm.UnitCostBase,
    sm.Quantity * sm.UnitCostBase AS TotalCostBase,
    dt.Code                 AS SourceDocumentTypeCode,
    sm.SourceRecordId,
    sm.JournalEntryId
FROM dbo.StockMovement AS sm
INNER JOIN dbo.Item AS i
    ON i.Id = sm.ItemId
   AND i.IsDeleted = 0
   AND i.IsSimulated = 0
INNER JOIN dbo.Warehouse AS w
    ON w.Id = sm.WarehouseId
   AND w.IsDeleted = 0
   AND w.IsSimulated = 0
LEFT JOIN dbo.StorageLocation AS sl
    ON sl.Id = sm.StorageLocationId
   AND sl.IsDeleted = 0
LEFT JOIN dbo.StockBatch AS b
    ON b.Id = sm.StockBatchId
   AND b.IsDeleted = 0
LEFT JOIN dbo.StockStatus AS fss
    ON fss.Id = sm.FromStockStatusId
   AND fss.IsDeleted = 0
LEFT JOIN dbo.StockStatus AS tss
    ON tss.Id = sm.ToStockStatusId
   AND tss.IsDeleted = 0
LEFT JOIN dbo.DocumentType AS dt
    ON dt.Id = sm.SourceDocumentTypeId
   AND dt.IsDeleted = 0;
GO
