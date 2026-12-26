-- Run from inside the Database folder (SQLCMD mode).
:ON ERROR EXIT
USE ArionDb;
GO
:r .\05_Triggers\01_Inventory\trg_StockMovement_PreventUpdateDelete.sql
:r .\05_Triggers\02_Finance\trg_JournalEntry_PreventPostedModification.sql
:r .\05_Triggers\02_Finance\trg_JournalLine_PreventPostedModification.sql
:r .\05_Triggers\03_Audit\trg_AuditChangeDetail_Immutable.sql
:r .\05_Triggers\03_Audit\trg_AuditLogEntry_Immutable.sql
PRINT '05_Deploy_Triggers.sql finished';
GO
