ALTER TABLE dbo.GoodsReceipt
    ADD CONSTRAINT FK_GoodsReceipt_SupplierReturnId FOREIGN KEY (SupplierReturnId) REFERENCES dbo.SupplierReturn(Id);
GO
