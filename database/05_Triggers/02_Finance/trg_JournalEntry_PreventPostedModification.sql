-- =============================================================================
-- trg_JournalEntry_PreventPostedModification
-- Table: dbo.JournalEntry
-- Events: UPDATE, DELETE
-- Responsibility: dbo.JournalEntry is append-only (no Draft/IsPosted column).
--                 Protects all posted journal entries; corrections must be
--                 recorded via a new reversing entry (ReversesJournalEntryId).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER dbo.trg_JournalEntry_PreventPostedModification
ON dbo.JournalEntry
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 52002, N'dbo.JournalEntry is immutable. UPDATE and DELETE are not allowed; post a reversing JournalEntry instead (FIN-017).', 1;
END;
GO
