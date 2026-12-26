-- Run from inside the Database folder (SQLCMD mode).
:ON ERROR EXIT
:r .\01_Deploy_Schema.sql
:r .\02_Deploy_SeedData.sql
-- :r .\03_Deploy_Views.sql
-- :r .\04_Deploy_StoredProcedures.sql
-- :r .\05_Deploy_Triggers.sql
