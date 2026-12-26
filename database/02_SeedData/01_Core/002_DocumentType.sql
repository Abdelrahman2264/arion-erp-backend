SET NOCOUNT ON;

DECLARE @DocType TABLE (Seq INT NOT NULL PRIMARY KEY, Code NVARCHAR(50) NOT NULL UNIQUE, Name NVARCHAR(100) NOT NULL,
                        ModuleCode NVARCHAR(20) NOT NULL, HasStatusLifecycle BIT NOT NULL);

INSERT INTO @DocType (Seq, Code, Name, ModuleCode, HasStatusLifecycle) VALUES
    (1, N'CustomerCompany', N'Customer Company', N'CRM', 1),
    (2, N'Lead', N'Lead', N'CRM', 1),
    (3, N'Opportunity', N'Opportunity', N'CRM', 1),
    (4, N'Quotation', N'Quotation', N'CRM', 1),
    (5, N'SalesOrder', N'Sales Order', N'SALES', 1),
    (6, N'OrderChangeRequest', N'Order Change Request', N'SALES', 1),
    (7, N'PlanningRun', N'Planning Run', N'PLANNING', 1),
    (8, N'PurchaseSuggestion', N'Purchase Suggestion', N'PLANNING', 1),
    (9, N'Supplier', N'Supplier', N'PROCUREMENT', 0),
    (10, N'PurchaseRequirement', N'Purchase Requirement', N'PROCUREMENT', 1),
    (11, N'PurchaseRequisition', N'Purchase Requisition', N'PROCUREMENT', 1),
    (12, N'PurchaseOrder', N'Purchase Order', N'PROCUREMENT', 1),
    (13, N'PoShipment', N'PO Shipment', N'PROCUREMENT', 1),
    (14, N'SupplierReturn', N'Supplier Return', N'PROCUREMENT', 1),
    (15, N'GoodsReceipt', N'Goods Receipt', N'INVENTORY', 1),
    (16, N'Reservation', N'Reservation', N'INVENTORY', 1),
    (17, N'StockIssue', N'Stock Issue', N'INVENTORY', 1),
    (18, N'FinishedGoodsReceipt', N'Finished Goods Receipt', N'INVENTORY', 1),
    (19, N'StockTransfer', N'Stock Transfer', N'INVENTORY', 1),
    (20, N'StockCount', N'Stock Count', N'INVENTORY', 1),
    (21, N'StockAdjustment', N'Stock Adjustment', N'INVENTORY', 1),
    (22, N'QuarantineCase', N'Quarantine Case', N'INVENTORY', 1),
    (23, N'ReturnReceipt', N'Return Receipt', N'INVENTORY', 1),
    (24, N'BatchNumber', N'Batch Number', N'INVENTORY', 0),
    (25, N'Bom', N'BOM', N'PRODUCTION', 1),
    (26, N'ProductionOrder', N'Production Order', N'PRODUCTION', 1),
    (27, N'ProductionBatch', N'Production Batch', N'PRODUCTION', 1),
    (28, N'Unit', N'Unit', N'PRODUCTION', 1),
    (29, N'UnitSerial', N'Unit Serial', N'PRODUCTION', 0),
    (30, N'AssemblyIssue', N'Assembly Issue', N'PRODUCTION', 1),
    (31, N'ScrapRecord', N'Scrap Record', N'PRODUCTION', 0),
    (32, N'Inspection', N'Inspection', N'QUALITY', 1),
    (33, N'NonConformanceReport', N'Non Conformance Report', N'QUALITY', 1),
    (34, N'PickList', N'Pick List', N'LOGISTICS', 1),
    (35, N'DeliveryOrder', N'Delivery Order', N'LOGISTICS', 1),
    (36, N'ReturnShipment', N'Return Shipment', N'LOGISTICS', 1),
    (37, N'Ticket', N'Ticket', N'SERVICE', 1),
    (38, N'SparePartRequest', N'Spare Part Request', N'SERVICE', 1),
    (39, N'CustomerReturn', N'Customer Return', N'SERVICE', 1),
    (40, N'JournalEntry', N'Journal Entry', N'FINANCE', 0),
    (41, N'SalesInvoice', N'Sales Invoice', N'FINANCE', 1),
    (42, N'SupplierInvoice', N'Supplier Invoice', N'FINANCE', 1),
    (43, N'Payment', N'Payment', N'FINANCE', 1),
    (44, N'FiscalPeriod', N'Fiscal Period', N'FINANCE', 1),
    (45, N'PeriodClosing', N'Period Closing', N'FINANCE', 1),
    (46, N'Budget', N'Budget', N'FINANCE', 1),
    (47, N'RevaluationRun', N'Revaluation Run', N'FINANCE', 1),
    (48, N'BankStatement', N'Bank Statement', N'FINANCE', 1),
    (49, N'BankReconciliation', N'Bank Reconciliation', N'FINANCE', 1),
    (50, N'FixedAsset', N'Fixed Asset', N'FINANCE', 1),
    (51, N'DepreciationRun', N'Depreciation Run', N'FINANCE', 1),
    (52, N'AssetDisposal', N'Asset Disposal', N'FINANCE', 1),
    (53, N'Employee', N'Employee', N'HR', 0),
    (54, N'Vacancy', N'Vacancy', N'HR', 1),
    (55, N'JobApplication', N'Job Application', N'HR', 1),
    (56, N'JobOffer', N'Job Offer', N'HR', 1),
    (57, N'SalaryStructure', N'Salary Structure', N'HR', 1),
    (58, N'PayrollRun', N'Payroll Run', N'HR', 1),
    (59, N'PayrollRuleSet', N'Payroll Rule Set', N'HR', 1),
    (60, N'Payslip', N'Payslip', N'HR', 0),
    (61, N'TrainingDataset', N'Training Dataset', N'AI', 1),
    (62, N'AiModelVersion', N'AI Model Version', N'AI', 1),
    (63, N'AiJob', N'AI Job', N'AI', 1),
    (64, N'ForecastRun', N'Forecast Run', N'AI', 1),
    (65, N'ForecastOverride', N'Forecast Override', N'AI', 1),
    (66, N'RiskAlert', N'Risk Alert', N'AI', 1),
    (67, N'ApprovalRequest', N'Approval Request', N'PLATFORM', 1),
    (68, N'NotificationDelivery', N'Notification Delivery', N'PLATFORM', 1);

-- Statuses: DocType, Code, Name, SortOrder, IsInitial, IsTerminal
-- Exactly one initial status per document type (UX_StatusDefinition_Initial).

SET IDENTITY_INSERT dbo.DocumentType ON;

INSERT INTO dbo.DocumentType (Id, Code, Name, AppModuleId, HasStatusLifecycle, CreatedById)
SELECT v.Seq, v.Code, v.Name, m.Id, v.HasStatusLifecycle, 1
FROM @DocType v
JOIN dbo.AppModule m ON m.Code = v.ModuleCode AND m.IsDeleted = 0
WHERE NOT EXISTS (SELECT 1 FROM dbo.DocumentType d WHERE d.Id = v.Seq)
ORDER BY v.Seq;

SET IDENTITY_INSERT dbo.DocumentType OFF;

-- -----------------------------------------------------------------------------

UPDATE d
SET d.AppModuleId = am.Id, d.HasStatusLifecycle = v.HasStatusLifecycle, d.IsActive = 1,
    d.UpdatedAt = SYSUTCDATETIME(), d.UpdatedById = 1
FROM dbo.DocumentType d
JOIN @DocType v ON v.Code = d.Code
JOIN dbo.AppModule am ON am.Code = v.ModuleCode AND am.IsDeleted = 0
WHERE d.IsDeleted = 0
  AND (d.AppModuleId <> am.Id OR d.HasStatusLifecycle <> v.HasStatusLifecycle OR d.IsActive = 0);
GO
