-- =============================================================================
-- trg_AuditLogEntry_Immutable
-- Table: dbo.AuditLogEntry
-- Events: UPDATE, DELETE
-- Responsibility: Protects immutable security and ERP audit trail (SEC-008 / NFR-019).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER dbo.trg_AuditLogEntry_Immutable
ON dbo.AuditLogEntry
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 52005, N'dbo.AuditLogEntry is immutable. UPDATE and DELETE are prohibited (SEC-008).', 1;
END;
GO
