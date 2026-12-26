SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TicketRating (
    Id          BIGINT         NOT NULL IDENTITY(1,1),
    TicketId    BIGINT         NOT NULL,
    Score       TINYINT        NOT NULL,
    Comment     NVARCHAR(1000) NULL,
    RatedAt     DATETIME2(3)   NOT NULL,
    IsDeleted   BIT            NOT NULL CONSTRAINT DF_TicketRating_IsDeleted DEFAULT 0,
    CreatedAt   DATETIME2(3)   NOT NULL CONSTRAINT DF_TicketRating_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById BIGINT         NOT NULL,
    UpdatedAt   DATETIME2(3)   NULL,
    UpdatedById BIGINT         NULL,
    RowVersion  ROWVERSION     NOT NULL,
    DeletedAt   DATETIME2(3)   NULL,
    DeletedById BIGINT         NULL,

    CONSTRAINT PK_TicketRating PRIMARY KEY (Id),
    CONSTRAINT CK_TicketRating_Score CHECK (Score BETWEEN 1 AND 5),
    CONSTRAINT FK_TicketRating_TicketId FOREIGN KEY (TicketId) REFERENCES dbo.Ticket(Id),
    CONSTRAINT FK_TicketRating_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketRating_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketRating_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

CREATE UNIQUE INDEX UX_TicketRating
    ON dbo.TicketRating (TicketId)
    WHERE IsDeleted = 0;
GO
