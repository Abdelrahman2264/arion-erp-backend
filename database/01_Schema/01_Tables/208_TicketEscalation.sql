SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TicketEscalation (
    Id             BIGINT       NOT NULL IDENTITY(1,1),
    TicketId       BIGINT       NOT NULL,
    EscalationType NVARCHAR(7)  NOT NULL,
    SlaKind        NVARCHAR(10) NOT NULL,
    EscalatedToId  BIGINT       NOT NULL,
    EscalatedAt    DATETIME2(3) NOT NULL,
    AcknowledgedAt DATETIME2(3) NULL,
    IsDeleted      BIT          NOT NULL CONSTRAINT DF_TicketEscalation_IsDeleted DEFAULT 0,
    CreatedAt      DATETIME2(3) NOT NULL CONSTRAINT DF_TicketEscalation_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById    BIGINT       NOT NULL,
    UpdatedAt      DATETIME2(3) NULL,
    UpdatedById    BIGINT       NULL,
    RowVersion     ROWVERSION   NOT NULL,
    DeletedAt      DATETIME2(3) NULL,
    DeletedById    BIGINT       NULL,

    CONSTRAINT PK_TicketEscalation PRIMARY KEY (Id),
    CONSTRAINT CK_TicketEscalation_EscalationType CHECK (EscalationType IN ('Warning','Breach')),
    CONSTRAINT CK_TicketEscalation_SlaKind CHECK (SlaKind IN ('Response','Resolution')),
    CONSTRAINT FK_TicketEscalation_TicketId FOREIGN KEY (TicketId) REFERENCES dbo.Ticket(Id),
    CONSTRAINT FK_TicketEscalation_EscalatedToId FOREIGN KEY (EscalatedToId) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketEscalation_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketEscalation_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketEscalation_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TicketEscalation_Ticket ON dbo.TicketEscalation (TicketId);
CREATE NONCLUSTERED INDEX IX_TicketEscalation_EscalatedTo ON dbo.TicketEscalation (EscalatedToId);
GO
