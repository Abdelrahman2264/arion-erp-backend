ALTER TABLE dbo.PurchaseOrderLine
    ADD CONSTRAINT FK_PurchaseOrderLine_PurchaseRequisitionLineId FOREIGN KEY (PurchaseRequisitionLineId) REFERENCES dbo.PurchaseRequisitionLine(Id);
GO
