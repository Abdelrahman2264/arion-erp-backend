-- Run ONLY after the C# services pass your tests and the application calls them.
-- Also remove these files from 00_Deploy_All.sql, or a redeploy brings them back.
DROP PROCEDURE IF EXISTS dbo.usp_PostPurchaseReceiving;
DROP PROCEDURE IF EXISTS dbo.usp_SubmitSalesOrder;
DROP PROCEDURE IF EXISTS dbo.usp_ConfirmSalesOrder;
DROP PROCEDURE IF EXISTS dbo.usp_PostCustomerPayment;
DROP PROCEDURE IF EXISTS dbo.usp_PostSupplierPayment;
