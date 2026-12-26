SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_ReturnReceipt_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Received, Closed
CREATE TABLE dbo.ReturnReceipt (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    ReceiptNumber        NVARCHAR(30) NOT NULL,
    CustomerReturnId     BIGINT       NOT NULL,
    WarehouseId          BIGINT       NOT NULL,
    FactoryId            BIGINT       NOT NULL,
    ReceiptDate          DATE         NOT NULL,
    StatusDocumentTypeId BIGINT       NOT NULL,
    StatusId             BIGINT       NOT NULL,
    IsSimulated          BIT          NOT NULL CONSTRAINT DF_ReturnReceipt_IsSimulated DEFAULT 0,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_ReturnReceipt_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_ReturnReceipt_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_ReturnReceipt PRIMARY KEY (Id),
    CONSTRAINT FK_ReturnReceipt_CustomerReturnId FOREIGN KEY (CustomerReturnId) REFERENCES dbo.CustomerReturn(Id),
    CONSTRAINT FK_ReturnReceipt_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_ReturnReceipt_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_ReturnReceipt_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_ReturnReceipt_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_ReturnReceipt_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReturnReceipt_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_ReturnReceipt_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ReturnReceipt_Number
    ON dbo.ReturnReceipt (ReceiptNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_ReturnReceipt_CustomerReturn ON dbo.ReturnReceipt (CustomerReturnId);
CREATE NONCLUSTERED INDEX IX_ReturnReceipt_Warehouse ON dbo.ReturnReceipt (WarehouseId);
CREATE NONCLUSTERED INDEX IX_ReturnReceipt_Factory ON dbo.ReturnReceipt (FactoryId);
CREATE NONCLUSTERED INDEX IX_ReturnReceipt_StatusDocumentTypeId_StatusId ON dbo.ReturnReceipt (StatusDocumentTypeId, StatusId);
GO
