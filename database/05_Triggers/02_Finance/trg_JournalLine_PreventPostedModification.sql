-- Lines are immutable. All lines of an entry must be inserted by ONE statement:
-- after each insert the entry's lines must equal its header totals, so nothing
-- can be added to a completed entry (all amounts are positive).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER dbo.trg_JournalLine_PreventPostedModification
ON dbo.JournalLine
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 52003, N'dbo.JournalLine is immutable. Post a reversing JournalEntry instead (FIN-017).', 1;

    IF EXISTS (
        SELECT 1
        FROM dbo.JournalEntry AS je
        JOIN dbo.JournalLine AS jl ON jl.JournalEntryId = je.Id
        WHERE je.Id IN (SELECT JournalEntryId FROM inserted)
        GROUP BY je.Id, je.TotalDebitBase, je.TotalCreditBase
        HAVING SUM(jl.DebitBase) <> je.TotalDebitBase OR SUM(jl.CreditBase) <> je.TotalCreditBase
    )
        THROW 52004, N'JournalLine totals must equal the JournalEntry header totals.', 1;
END;
GO
