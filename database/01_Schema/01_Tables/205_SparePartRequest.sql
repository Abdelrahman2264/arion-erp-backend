SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_SparePartRequest_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Requested, Approved, Rejected, Issued, Cancelled
CREATE TABLE dbo.SparePartRequest (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    RequestNumber        NVARCHAR(30)  NOT NULL,
    TicketId             BIGINT        NOT NULL,
    WarehouseId          BIGINT        NOT NULL,  -- Source warehouse
    FactoryId            BIGINT        NOT NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    Notes                NVARCHAR(500) NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_SparePartRequest_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_SparePartRequest_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_SparePartRequest_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_SparePartRequest PRIMARY KEY (Id),
    CONSTRAINT FK_SparePartRequest_TicketId FOREIGN KEY (TicketId) REFERENCES dbo.Ticket(Id),
    CONSTRAINT FK_SparePartRequest_WarehouseId FOREIGN KEY (WarehouseId) REFERENCES dbo.Warehouse(Id),
    CONSTRAINT FK_SparePartRequest_FactoryId FOREIGN KEY (FactoryId) REFERENCES dbo.Factory(Id),
    CONSTRAINT FK_SparePartRequest_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_SparePartRequest_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_SparePartRequest_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SparePartRequest_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_SparePartRequest_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_SparePartRequest_Number
    ON dbo.SparePartRequest (RequestNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_SparePartRequest_Ticket ON dbo.SparePartRequest (TicketId);
CREATE NONCLUSTERED INDEX IX_SparePartRequest_Warehouse ON dbo.SparePartRequest (WarehouseId);
CREATE NONCLUSTERED INDEX IX_SparePartRequest_Factory ON dbo.SparePartRequest (FactoryId);
CREATE NONCLUSTERED INDEX IX_SparePartRequest_StatusDocumentTypeId_StatusId ON dbo.SparePartRequest (StatusDocumentTypeId, StatusId);
GO
