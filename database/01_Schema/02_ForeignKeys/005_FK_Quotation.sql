-- Composite FK; needs UX_QuotationVersion_FkTarget on dbo.QuotationVersion
ALTER TABLE dbo.Quotation
    ADD CONSTRAINT FK_Quotation_Accepted FOREIGN KEY (AcceptedVersionId, Id) REFERENCES dbo.QuotationVersion(Id, QuotationId);
GO
