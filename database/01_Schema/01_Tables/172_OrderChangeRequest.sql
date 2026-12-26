SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_OrderChangeRequest_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: Requested, Approved, Rejected, Applied
CREATE TABLE dbo.OrderChangeRequest (
    Id                   BIGINT        NOT NULL IDENTITY(1,1),
    ChangeNumber         NVARCHAR(30)  NOT NULL,
    SalesOrderId         BIGINT        NOT NULL,
    ChangeType           NVARCHAR(10)  NOT NULL,
    Reason               NVARCHAR(500) NOT NULL,
    StatusDocumentTypeId BIGINT        NOT NULL,
    StatusId             BIGINT        NOT NULL,
    FollowUpOrderId      BIGINT        NULL,  -- Remainder order created by a split
    AppliedAt            DATETIME2(3)  NULL,
    IsSimulated          BIT           NOT NULL CONSTRAINT DF_OrderChangeRequest_IsSimulated DEFAULT 0,
    IsDeleted            BIT           NOT NULL CONSTRAINT DF_OrderChangeRequest_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3)  NOT NULL CONSTRAINT DF_OrderChangeRequest_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT        NOT NULL,
    UpdatedAt            DATETIME2(3)  NULL,
    UpdatedById          BIGINT        NULL,
    RowVersion           ROWVERSION    NOT NULL,
    DeletedAt            DATETIME2(3)  NULL,
    DeletedById          BIGINT        NULL,

    CONSTRAINT PK_OrderChangeRequest PRIMARY KEY (Id),
    CONSTRAINT CK_OrderChangeRequest_ChangeType CHECK (ChangeType IN ('Quantity','Date','Split')),
    CONSTRAINT FK_OrderChangeRequest_SalesOrderId FOREIGN KEY (SalesOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_OrderChangeRequest_FollowUpOrderId FOREIGN KEY (FollowUpOrderId) REFERENCES dbo.SalesOrder(Id),
    CONSTRAINT FK_OrderChangeRequest_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_OrderChangeRequest_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_OrderChangeRequest_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_OrderChangeRequest_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_OrderChangeRequest_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_ChangeNumber
    ON dbo.OrderChangeRequest (ChangeNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_OrderChangeRequest_SalesOrder ON dbo.OrderChangeRequest (SalesOrderId);
CREATE NONCLUSTERED INDEX IX_OrderChangeRequest_FollowUpOrder ON dbo.OrderChangeRequest (FollowUpOrderId) WHERE FollowUpOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_OrderChangeRequest_StatusDocumentTypeId_StatusId ON dbo.OrderChangeRequest (StatusDocumentTypeId, StatusId);
GO
