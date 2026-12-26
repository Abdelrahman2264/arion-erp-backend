SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- CK_Ticket_StatusDocumentTypeId is added by 002_SeedData.sql (it needs the DocumentType id)
-- STATUSES: New, Assigned, InProgress, WaitingForParts, Resolved, Closed, Reopened, Rejected
-- TRIGGER (on the type code): Repair and Complaint tickets need InstalledEquipmentId;
--   Installation tickets need DeliveryOrderId or InstalledEquipmentId; GeneralInquiry needs neither
CREATE TABLE dbo.Ticket (
    Id                      BIGINT         NOT NULL IDENTITY(1,1),
    TicketNumber            NVARCHAR(30)   NOT NULL,
    CustomerCompanyId       BIGINT         NOT NULL,
    InstalledEquipmentId    BIGINT         NULL,
    DeliveryOrderId         BIGINT         NULL,      -- Installation tickets
    TicketTypeId            BIGINT         NOT NULL,  -- Repair, Installation, Complaint, GeneralInquiry
    PriorityId              BIGINT         NOT NULL,  -- Critical, High, Medium, Low
    RaisedByContactId       BIGINT         NULL,      -- Set for portal tickets
    Channel                 NVARCHAR(6)    NOT NULL,
    Subject                 NVARCHAR(200)  NOT NULL,
    Description             NVARCHAR(2000) NULL,
    FaultCategoryId         BIGINT         NULL,      -- Shared with QC defect types for AI
    WarrantyResult          NVARCHAR(13)   NOT NULL,
    OutOfWarrantyHandlingId BIGINT         NULL,      -- PaidService or Rejected
    OutOfWarrantyNote       NVARCHAR(300)  NULL,
    StatusDocumentTypeId    BIGINT         NOT NULL,
    StatusId                BIGINT         NOT NULL,
    ReopenedCount           INT            NOT NULL,
    ResolutionNotes         NVARCHAR(2000) NULL,
    ClosedAt                DATETIME2(3)   NULL,
    IsSimulated             BIT            NOT NULL CONSTRAINT DF_Ticket_IsSimulated DEFAULT 0,
    IsDeleted               BIT            NOT NULL CONSTRAINT DF_Ticket_IsDeleted DEFAULT 0,
    CreatedAt               DATETIME2(3)   NOT NULL CONSTRAINT DF_Ticket_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById             BIGINT         NOT NULL,
    UpdatedAt               DATETIME2(3)   NULL,
    UpdatedById             BIGINT         NULL,
    RowVersion              ROWVERSION     NOT NULL,
    DeletedAt               DATETIME2(3)   NULL,
    DeletedById             BIGINT         NULL,

    CONSTRAINT PK_Ticket PRIMARY KEY (Id),
    CONSTRAINT CK_Ticket CHECK (Channel IN ('Portal','Agent') AND WarrantyResult IN ('InWarranty','OutOfWarranty','NotApplicable')),
    CONSTRAINT FK_Ticket_CustomerCompanyId FOREIGN KEY (CustomerCompanyId) REFERENCES dbo.CustomerCompany(Id),
    CONSTRAINT FK_Ticket_InstalledEquipmentId FOREIGN KEY (InstalledEquipmentId) REFERENCES dbo.InstalledEquipment(Id),
    CONSTRAINT FK_Ticket_DeliveryOrderId FOREIGN KEY (DeliveryOrderId) REFERENCES dbo.DeliveryOrder(Id),
    CONSTRAINT FK_Ticket_TicketTypeId FOREIGN KEY (TicketTypeId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_Ticket_PriorityId FOREIGN KEY (PriorityId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_Ticket_RaisedByContactId FOREIGN KEY (RaisedByContactId) REFERENCES dbo.CustomerContact(Id),
    CONSTRAINT FK_Ticket_FaultCategoryId FOREIGN KEY (FaultCategoryId) REFERENCES dbo.DefectType(Id),
    CONSTRAINT FK_Ticket_OutOfWarrantyHandlingId FOREIGN KEY (OutOfWarrantyHandlingId) REFERENCES dbo.CodeValue(Id),
    CONSTRAINT FK_Ticket_StatusDocumentTypeId FOREIGN KEY (StatusDocumentTypeId) REFERENCES dbo.DocumentType(Id),
    CONSTRAINT FK_Ticket_Status FOREIGN KEY (StatusDocumentTypeId, StatusId) REFERENCES dbo.StatusDefinition(DocumentTypeId, Id),
    CONSTRAINT FK_Ticket_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Ticket_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_Ticket_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Ticket_Number
    ON dbo.Ticket (TicketNumber);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_Ticket_CustomerCompany ON dbo.Ticket (CustomerCompanyId);
CREATE NONCLUSTERED INDEX IX_Ticket_InstalledEquipment ON dbo.Ticket (InstalledEquipmentId) WHERE InstalledEquipmentId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Ticket_DeliveryOrder ON dbo.Ticket (DeliveryOrderId) WHERE DeliveryOrderId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Ticket_RaisedByContact ON dbo.Ticket (RaisedByContactId) WHERE RaisedByContactId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Ticket_FaultCategory ON dbo.Ticket (FaultCategoryId) WHERE FaultCategoryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Ticket_StatusDocumentTypeId_StatusId ON dbo.Ticket (StatusDocumentTypeId, StatusId);
CREATE NONCLUSTERED INDEX IX_Ticket_TicketType ON dbo.Ticket (TicketTypeId);
CREATE NONCLUSTERED INDEX IX_Ticket_Priority ON dbo.Ticket (PriorityId);
CREATE NONCLUSTERED INDEX IX_Ticket_OutOfWarrantyHandling ON dbo.Ticket (OutOfWarrantyHandlingId) WHERE OutOfWarrantyHandlingId IS NOT NULL;
GO
