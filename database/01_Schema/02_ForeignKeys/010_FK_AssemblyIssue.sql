ALTER TABLE dbo.AssemblyIssue
    ADD CONSTRAINT FK_AssemblyIssue_NonConformanceReportId FOREIGN KEY (NonConformanceReportId) REFERENCES dbo.NonConformanceReport(Id);
GO
