ALTER TABLE dbo.SalesOrder
    ADD CONSTRAINT FK_SalesOrder_ReplacementForReturnId FOREIGN KEY (ReplacementForReturnId) REFERENCES dbo.CustomerReturn(Id);
GO
