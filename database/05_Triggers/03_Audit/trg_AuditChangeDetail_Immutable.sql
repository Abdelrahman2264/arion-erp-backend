-- =============================================================================
-- trg_AuditChangeDetail_Immutable
-- Table: dbo.AuditChangeDetail
-- Events: UPDATE, DELETE
-- Responsibility: Protects field-level audit change history (SEC-008 / NFR-019).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER dbo.trg_AuditChangeDetail_Immutable
ON dbo.AuditChangeDetail
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 52006, N'dbo.AuditChangeDetail is immutable. UPDATE and DELETE are prohibited (SEC-008).', 1;
END;
GO
