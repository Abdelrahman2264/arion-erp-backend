ALTER TABLE dbo.StockBatch
    ADD CONSTRAINT FK_StockBatch_GoodsReceiptLineId FOREIGN KEY (GoodsReceiptLineId) REFERENCES dbo.GoodsReceiptLine(Id);
GO
