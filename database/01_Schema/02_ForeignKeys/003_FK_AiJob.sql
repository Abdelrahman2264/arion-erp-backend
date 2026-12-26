ALTER TABLE dbo.AiJob
    ADD CONSTRAINT FK_AiJob_AiModelVersionId FOREIGN KEY (AiModelVersionId) REFERENCES dbo.AiModelVersion(Id);
GO
