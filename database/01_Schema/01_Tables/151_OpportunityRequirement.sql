SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.OpportunityRequirement (
    Id                    BIGINT        NOT NULL IDENTITY(1,1),
    OpportunityId         BIGINT        NOT NULL,
    ProductLineId         BIGINT        NULL,
    ProductModelId        BIGINT        NOT NULL,
    Quantity              DECIMAL(18,3) NOT NULL,
    RequestedDeliveryDate DATE          NULL,
    IsDeleted             BIT           NOT NULL CONSTRAINT DF_OpportunityRequirement_IsDeleted DEFAULT 0,
    CreatedAt             DATETIME2(3)  NOT NULL CONSTRAINT DF_OpportunityRequirement_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById           BIGINT        NOT NULL,
    UpdatedAt             DATETIME2(3)  NULL,
    UpdatedById           BIGINT        NULL,
    RowVersion            ROWVERSION    NOT NULL,
    DeletedAt             DATETIME2(3)  NULL,
    DeletedById           BIGINT        NULL,

    CONSTRAINT PK_OpportunityRequirement PRIMARY KEY (Id),
    CONSTRAINT FK_OpportunityRequirement_OpportunityId FOREIGN KEY (OpportunityId) REFERENCES dbo.Opportunity(Id),
    CONSTRAINT FK_OpportunityRequirement_ProductLineId FOREIGN KEY (ProductLineId) REFERENCES dbo.ProductLine(Id),
    CONSTRAINT FK_OpportunityRequirement_ProductModelId FOREIGN KEY (ProductModelId) REFERENCES dbo.ProductModel(Id),
    CONSTRAINT FK_OpportunityRequirement_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_OpportunityRequirement_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_OpportunityRequirement_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_OpportunityRequirement_Opportunity ON dbo.OpportunityRequirement (OpportunityId);
CREATE NONCLUSTERED INDEX IX_OpportunityRequirement_ProductLine ON dbo.OpportunityRequirement (ProductLineId) WHERE ProductLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_OpportunityRequirement_ProductModel ON dbo.OpportunityRequirement (ProductModelId);
GO
