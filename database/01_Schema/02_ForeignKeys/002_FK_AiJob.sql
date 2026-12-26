ALTER TABLE dbo.AiJob
    ADD CONSTRAINT FK_AiJob_TrainingDatasetId FOREIGN KEY (TrainingDatasetId) REFERENCES dbo.TrainingDataset(Id);
GO
