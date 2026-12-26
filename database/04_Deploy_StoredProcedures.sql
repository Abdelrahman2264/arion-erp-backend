-- Run from inside the Database folder (SQLCMD mode).
:ON ERROR EXIT
USE ArionDb;
GO
:r .\04_StoredProcedures\01_System\usp_AllocateDocumentNumber.sql
:r .\04_StoredProcedures\01_System\usp_ChangeDocumentStatus.sql
:r .\04_StoredProcedures\02_Approvals\usp_SubmitForApproval.sql
:r .\04_StoredProcedures\02_Approvals\usp_ProcessApprovalDecision.sql
:r .\04_StoredProcedures\03_Inventory\usp_PostStockMovement.sql
:r .\04_StoredProcedures\01_System\usp_GetAvailableTransitions.sql
:r .\04_StoredProcedures\02_Approvals\usp_GetPendingApprovals.sql
:r .\04_StoredProcedures\03_Inventory\usp_CalculateInventoryValuation.sql
:r .\04_StoredProcedures\03_Inventory\usp_GetAvailableStock.sql
:r .\04_StoredProcedures\03_Inventory\usp_PostStockAdjustment.sql
:r .\04_StoredProcedures\03_Inventory\usp_PostStockCount.sql
:r .\04_StoredProcedures\03_Inventory\usp_ReleaseStockReservation.sql
:r .\04_StoredProcedures\03_Inventory\usp_ReserveStock.sql
:r .\04_StoredProcedures\03_Inventory\usp_TransferStock.sql
:r .\04_StoredProcedures\04_Purchasing\usp_ApprovePurchaseOrder.sql
:r .\04_StoredProcedures\04_Purchasing\usp_ClosePurchaseOrder.sql
:r .\04_StoredProcedures\04_Purchasing\usp_CreatePurchaseOrder.sql
:r .\04_StoredProcedures\04_Purchasing\usp_MatchSupplierInvoice.sql
:r .\04_StoredProcedures\04_Purchasing\usp_SubmitPurchaseOrder.sql
:r .\04_StoredProcedures\05_Sales\usp_CheckCustomerCredit.sql
:r .\04_StoredProcedures\05_Sales\usp_ConvertQuotationToSalesOrder.sql
:r .\04_StoredProcedures\05_Sales\usp_CreateQuotation.sql
:r .\04_StoredProcedures\05_Sales\usp_CreateSalesOrder.sql
:r .\04_StoredProcedures\05_Sales\usp_ReserveSalesOrderStock.sql
:r .\04_StoredProcedures\06_Production\usp_CalculateMaterialRequirements.sql
:r .\04_StoredProcedures\06_Production\usp_CloseProductionOrder.sql
:r .\04_StoredProcedures\06_Production\usp_CreateProductionOrder.sql
:r .\04_StoredProcedures\06_Production\usp_IssueProductionMaterials.sql
:r .\04_StoredProcedures\06_Production\usp_RecordProductionOutput.sql
:r .\04_StoredProcedures\06_Production\usp_ReleaseProductionOrder.sql
:r .\04_StoredProcedures\06_Production\usp_ReserveProductionMaterials.sql
:r .\04_StoredProcedures\07_QualityControl\usp_CreateReworkOrder.sql
:r .\04_StoredProcedures\07_QualityControl\usp_PostScrap.sql
:r .\04_StoredProcedures\07_QualityControl\usp_QuarantineStock.sql
:r .\04_StoredProcedures\07_QualityControl\usp_RecordInspectionResult.sql
:r .\04_StoredProcedures\07_QualityControl\usp_RecordNonConformance.sql
:r .\04_StoredProcedures\07_QualityControl\usp_ReleaseQualityHold.sql
:r .\04_StoredProcedures\09_Finance\usp_CalculateTrialBalance.sql
:r .\04_StoredProcedures\09_Finance\usp_CloseFiscalPeriod.sql
:r .\04_StoredProcedures\09_Finance\usp_GenerateJournalEntry.sql
:r .\04_StoredProcedures\09_Finance\usp_PostJournalEntry.sql
:r .\04_StoredProcedures\09_Finance\usp_ReverseJournalEntry.sql
:r .\04_StoredProcedures\10_HR\usp_CalculatePayroll.sql
:r .\04_StoredProcedures\10_HR\usp_GeneratePayslips.sql
:r .\04_StoredProcedures\10_HR\usp_PostPayroll.sql
:r .\04_StoredProcedures\10_HR\usp_ProcessLeaveRequest.sql
:r .\04_StoredProcedures\10_HR\usp_RecordAttendance.sql
:r .\04_StoredProcedures\11_Notifications\usp_ArchiveExpiredSessions.sql
:r .\04_StoredProcedures\11_Notifications\usp_CreateNotification.sql
:r .\04_StoredProcedures\11_Notifications\usp_ProcessNotificationRules.sql
:r .\04_StoredProcedures\11_Notifications\usp_RecordAuditEvent.sql
PRINT '04_Deploy_StoredProcedures.sql finished';
GO
