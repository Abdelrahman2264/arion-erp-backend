ALTER TABLE dbo.Reservation
    ADD CONSTRAINT FK_Reservation_ConsumedByIssueLineId FOREIGN KEY (ConsumedByIssueLineId) REFERENCES dbo.StockIssueLine(Id);
GO
