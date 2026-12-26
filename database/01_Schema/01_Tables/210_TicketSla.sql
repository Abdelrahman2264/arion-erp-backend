SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TicketSla (
    Id              BIGINT       NOT NULL IDENTITY(1,1),
    TicketId        BIGINT       NOT NULL,
    SlaPolicyId     BIGINT       NOT NULL,
    ResponseDueAt   DATETIME2(3) NOT NULL,
    ResolutionDueAt DATETIME2(3) NOT NULL,
    RespondedAt     DATETIME2(3) NULL,
    ResolvedAt      DATETIME2(3) NULL,
    ResponseState   NVARCHAR(8)  NOT NULL,
    ResolutionState NVARCHAR(8)  NOT NULL,
    IsDeleted       BIT          NOT NULL CONSTRAINT DF_TicketSla_IsDeleted DEFAULT 0,
    CreatedAt       DATETIME2(3) NOT NULL CONSTRAINT DF_TicketSla_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById     BIGINT       NOT NULL,
    UpdatedAt       DATETIME2(3) NULL,
    UpdatedById     BIGINT       NULL,
    RowVersion      ROWVERSION   NOT NULL,
    DeletedAt       DATETIME2(3) NULL,
    DeletedById     BIGINT       NULL,

    CONSTRAINT PK_TicketSla PRIMARY KEY (Id),
    CONSTRAINT CK_TicketSla_ResponseState CHECK (ResponseState IN ('Running','Warning','Breached','Met','Stopped')),
    CONSTRAINT CK_TicketSla_ResolutionState CHECK (ResolutionState IN ('Running','Warning','Breached','Met','Stopped')),
    CONSTRAINT FK_TicketSla_TicketId FOREIGN KEY (TicketId) REFERENCES dbo.Ticket(Id),
    CONSTRAINT FK_TicketSla_SlaPolicyId FOREIGN KEY (SlaPolicyId) REFERENCES dbo.SlaPolicy(Id),
    CONSTRAINT FK_TicketSla_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketSla_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketSla_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TicketSla
    ON dbo.TicketSla (TicketId)
    WHERE IsDeleted = 0;

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TicketSla_SlaPolicy ON dbo.TicketSla (SlaPolicyId);
CREATE NONCLUSTERED INDEX IX_TicketSla_ResponseDueAt ON dbo.TicketSla (ResponseDueAt);
CREATE NONCLUSTERED INDEX IX_TicketSla_ResolutionDueAt ON dbo.TicketSla (ResolutionDueAt);
GO
