SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.TicketPartUsed (
    Id                     BIGINT        NOT NULL IDENTITY(1,1),
    TicketId               BIGINT        NOT NULL,
    ItemId                 BIGINT        NOT NULL,
    StockBatchId           BIGINT        NULL,
    Quantity               DECIMAL(18,3) NOT NULL,
    UnitOfMeasureId        BIGINT        NOT NULL,
    UnitCostBase           DECIMAL(18,4) NOT NULL,
    IsWarrantyCovered      BIT           NOT NULL,
    SparePartRequestLineId BIGINT        NULL,
    StockIssueLineId       BIGINT        NULL,
    JournalEntryId         BIGINT        NULL,  -- Warranty expense posting
    IsDeleted              BIT           NOT NULL CONSTRAINT DF_TicketPartUsed_IsDeleted DEFAULT 0,
    CreatedAt              DATETIME2(3)  NOT NULL CONSTRAINT DF_TicketPartUsed_CreatedAt DEFAULT SYSUTCDATETIME(),
    CreatedById            BIGINT        NOT NULL,
    UpdatedAt              DATETIME2(3)  NULL,
    UpdatedById            BIGINT        NULL,
    RowVersion             ROWVERSION    NOT NULL,
    DeletedAt              DATETIME2(3)  NULL,
    DeletedById            BIGINT        NULL,

    CONSTRAINT PK_TicketPartUsed PRIMARY KEY (Id),
    CONSTRAINT FK_TicketPartUsed_TicketId FOREIGN KEY (TicketId) REFERENCES dbo.Ticket(Id),
    CONSTRAINT FK_TicketPartUsed_ItemId FOREIGN KEY (ItemId) REFERENCES dbo.Item(Id),
    CONSTRAINT FK_TicketPartUsed_StockBatchId FOREIGN KEY (StockBatchId) REFERENCES dbo.StockBatch(Id),
    CONSTRAINT FK_TicketPartUsed_UnitOfMeasureId FOREIGN KEY (UnitOfMeasureId) REFERENCES dbo.UnitOfMeasure(Id),
    CONSTRAINT FK_TicketPartUsed_SparePartRequestLineId FOREIGN KEY (SparePartRequestLineId) REFERENCES dbo.SparePartRequestLine(Id),
    CONSTRAINT FK_TicketPartUsed_StockIssueLineId FOREIGN KEY (StockIssueLineId) REFERENCES dbo.StockIssueLine(Id),
    CONSTRAINT FK_TicketPartUsed_JournalEntryId FOREIGN KEY (JournalEntryId) REFERENCES dbo.JournalEntry(Id),
    CONSTRAINT FK_TicketPartUsed_CreatedBy FOREIGN KEY (CreatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketPartUsed_UpdatedBy FOREIGN KEY (UpdatedById) REFERENCES dbo.UserAccount(Id),
    CONSTRAINT FK_TicketPartUsed_DeletedBy FOREIGN KEY (DeletedById) REFERENCES dbo.UserAccount(Id)
);

-- Foreign key / search indexes
CREATE NONCLUSTERED INDEX IX_TicketPartUsed_Ticket ON dbo.TicketPartUsed (TicketId);
CREATE NONCLUSTERED INDEX IX_TicketPartUsed_Item ON dbo.TicketPartUsed (ItemId);
CREATE NONCLUSTERED INDEX IX_TicketPartUsed_StockBatch ON dbo.TicketPartUsed (StockBatchId) WHERE StockBatchId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TicketPartUsed_SparePartRequestLine ON dbo.TicketPartUsed (SparePartRequestLineId) WHERE SparePartRequestLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TicketPartUsed_StockIssueLine ON dbo.TicketPartUsed (StockIssueLineId) WHERE StockIssueLineId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TicketPartUsed_JournalEntry ON dbo.TicketPartUsed (JournalEntryId) WHERE JournalEntryId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_TicketPartUsed_UnitOfMeasure ON dbo.TicketPartUsed (UnitOfMeasureId);
GO
