-- =============================================================================
-- trg_StockMovement_PreventUpdateDelete
-- Table: dbo.StockMovement
-- Events: UPDATE, DELETE
-- Responsibility: Protects immutable inventory movement history. Corrections
--                 must be posted as new compensating StockMovement rows.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER dbo.trg_StockMovement_PreventUpdateDelete
ON dbo.StockMovement
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 52001, N'dbo.StockMovement is immutable. UPDATE and DELETE are not allowed; post a new compensating movement instead.', 1;
END;
GO
