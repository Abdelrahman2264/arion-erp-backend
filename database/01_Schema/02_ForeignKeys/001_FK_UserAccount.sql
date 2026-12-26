-- =============================================================================
-- Deferred foreign keys (circular references)
-- =============================================================================

ALTER TABLE dbo.UserAccount
    ADD CONSTRAINT FK_UserAccount_CustomerContact FOREIGN KEY (CustomerContactId) REFERENCES dbo.CustomerContact(Id);
GO
