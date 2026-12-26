SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TicketAssignment (
    Id                   BIGINT       NOT NULL IDENTITY(1,1),
    TicketId             BIGINT       NOT NULL,
    TechnicianProfileId  BIGINT       NOT NULL,
    AssignedById         BIGINT       NOT NULL,  -- Support agent
    AssignedAt           DATETIME2(3) NOT NULL,
    IsCurrent            BIT          NOT NULL,
    WorkloadAtAssignment INT          NULL,
    UnassignedAt         DATETIME2(3) NULL,
    IsDeleted            BIT          NOT NULL CONSTRAINT DF_TicketAssignment_IsDeleted DEFAULT 0,
    CreatedAt            DATETIME2(3) NOT NULL CONSTRAINT DF_TicketAssignment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById          BIGINT       NOT NULL,
    UpdatedAt            DATETIME2(3) NULL,
    UpdatedById          BIGINT       NULL,
    RowVersion           ROWVERSION   NOT NULL,
    DeletedAt            DATETIME2(3) NULL,
    DeletedById          BIGINT       NULL,

    CONSTRAINT PK_TicketAssignment PRIMARY KEY (Id),
    CONSTRAINT FK_TicketAssignment_TicketId FOREIGN KEY (TicketId) REFERENCES dbo.Ticket(Id),
    CONSTRAINT FK_TicketAssignment_TechnicianProfileId FOREIGN KEY (TechnicianProfileId) REFERENCES dbo.TechnicianProfile(Id),
    CONSTRAINT FK_TicketAssignment_AssignedById FOREIGN KEY (AssignedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketAssignment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketAssignment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketAssignment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_Assignment_Current
    ON dbo.TicketAssignment (TicketId)
    WHERE IsCurrent = 1 AND IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TicketAssignment_Ticket ON dbo.TicketAssignment (TicketId);
CREATE NONCLUSTERED INDEX IX_TicketAssignment_TechnicianProfile ON dbo.TicketAssignment (TechnicianProfileId);
CREATE NONCLUSTERED INDEX IX_TicketAssignment_AssignedBy ON dbo.TicketAssignment (AssignedById);
GO
