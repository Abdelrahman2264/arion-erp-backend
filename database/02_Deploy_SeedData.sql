-- Run from inside the Database folder (SQLCMD mode).
:ON ERROR EXIT
USE ArionDb;
GO
:r .\02_SeedData\01_Core\001_AppModule.sql
:r .\02_SeedData\01_Core\002_DocumentType.sql
:r .\02_SeedData\01_Core\003_StatusDefinition.sql
:r .\02_SeedData\01_Core\004_NumberSequence.sql
:r .\02_SeedData\01_Core\005_StatusDocumentTypeChecks.sql
:r .\02_SeedData\01_Core\006_StatusTransition.sql
:r .\02_SeedData\02_Reference\001_StockStatus.sql
:r .\02_SeedData\02_Reference\002_TaxCategory.sql
:r .\02_SeedData\02_Reference\003_ProductCategory.sql
:r .\02_SeedData\02_Reference\004_PaymentTerm.sql
:r .\02_SeedData\02_Reference\005_CodeList_CodeValue.sql
:r .\02_SeedData\03_Security\001_Role.sql
PRINT '02_Deploy_SeedData.sql finished';
GO
