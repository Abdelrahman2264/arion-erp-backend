SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.PoRevision (
    Id                      BIGINT         NOT NULL IDENTITY(1,1),
    PurchaseOrderId         BIGINT         NOT NULL,
    RevisionNo              INT            NOT NULL,
    Reason                  NVARCHAR(500)  NOT NULL,
    ChangeSummary           NVARCHAR(1000) NOT NULL,
    NewExpectedDeliveryDate DATE           NULL,
    SentAt                  DATETIME2(3)   NULL,
    SupplierResponse        NVARCHAR(15)   NOT NULL,
    RespondedAt             DATETIME2(3)   NULL,
    ResponseNotes           NVARCHAR(1000) NULL,
    IsDeleted               BIT            NOT NULL CONSTRAINT DF_PoRevision_IsDeleted DEFAULT 0,
    CreatedAt               DATETIME2(3)   NOT NULL CONSTRAINT DF_PoRevision_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById             BIGINT         NOT NULL,
    UpdatedAt               DATETIME2(3)   NULL,
    UpdatedById             BIGINT         NULL,
    RowVersion              ROWVERSION     NOT NULL,
    DeletedAt               DATETIME2(3)   NULL,
    DeletedById             BIGINT         NULL,

    CONSTRAINT PK_PoRevision PRIMARY KEY (Id),
    CONSTRAINT CK_PoRevision_SupplierResponse CHECK (SupplierResponse IN ('Pending','Accepted','Refused','CounterProposal')),
    CONSTRAINT FK_PoRevision_PurchaseOrderId FOREIGN KEY (PurchaseOrderId) REFERENCES dbo.PurchaseOrder(Id),
    CONSTRAINT FK_PoRevision_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PoRevision_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_PoRevision_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_PoRevision
    ON dbo.PoRevision (PurchaseOrderId, RevisionNo)
    WHERE IsDeleted = 0;
GO
