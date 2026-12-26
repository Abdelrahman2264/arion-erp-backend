SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TicketComment (
    Id                  BIGINT         NOT NULL IDENTITY(1,1),
    TicketId            BIGINT         NOT NULL,
    CommentType         NVARCHAR(14)   NOT NULL,
    Body                NVARCHAR(4000) NOT NULL,
    IsVisibleToCustomer BIT            NOT NULL,
    IsDeleted           BIT            NOT NULL CONSTRAINT DF_TicketComment_IsDeleted DEFAULT 0,
    CreatedAt           DATETIME2(3)   NOT NULL CONSTRAINT DF_TicketComment_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById         BIGINT         NOT NULL,
    UpdatedAt           DATETIME2(3)   NULL,
    UpdatedById         BIGINT         NULL,
    RowVersion          ROWVERSION     NOT NULL,
    DeletedAt           DATETIME2(3)   NULL,
    DeletedById         BIGINT         NULL,

    CONSTRAINT PK_TicketComment PRIMARY KEY (Id),
    CONSTRAINT CK_TicketComment_CommentType CHECK (CommentType IN ('Comment','TechnicianNote','System')),
    CONSTRAINT FK_TicketComment_TicketId FOREIGN KEY (TicketId) REFERENCES dbo.Ticket(Id),
    CONSTRAINT FK_TicketComment_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketComment_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketComment_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TicketComment_Ticket ON dbo.TicketComment (TicketId);
GO
