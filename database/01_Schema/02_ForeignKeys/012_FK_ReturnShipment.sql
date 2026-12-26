ALTER TABLE dbo.ReturnShipment
    ADD CONSTRAINT FK_ReturnShipment_SupplierReturnId FOREIGN KEY (SupplierReturnId) REFERENCES dbo.SupplierReturn(Id);
GO
