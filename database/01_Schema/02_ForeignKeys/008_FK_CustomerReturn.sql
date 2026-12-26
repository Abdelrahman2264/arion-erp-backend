ALTER TABLE dbo.CustomerReturn
    ADD CONSTRAINT FK_CustomerReturn_CreditNoteInvoiceId FOREIGN KEY (CreditNoteInvoiceId) REFERENCES dbo.SalesInvoice(Id);
GO
