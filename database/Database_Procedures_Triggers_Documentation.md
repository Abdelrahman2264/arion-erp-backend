# Database Stored Procedures & Triggers Documentation

> **Status:** Complete across all 10 active modules (`56` Stored Procedures, `5` Immutability Triggers, `55` Views, `244` Tables, `13` Deferred FK scripts, `11` Seed files).

## 1. Repository Layout (`385` Deployable Files)

```text
Database/
├── 00_Deploy_All.sql                  (master SQLCMD script, dependency order, 0 missing)
├── 01_Schema/
│   ├── 00_Database/                   (1 file: 001_CreateDatabase.sql)
│   ├── 01_Tables/                     (244 files: one per table, dependency order)
│   └── 02_ForeignKeys/                (13 files: deferred circular FKs)
├── 02_SeedData/
│   ├── 01_Core/                       (6 self-contained files)
│   └── 02_Reference/                  (5 self-contained files)
├── 03_Views/                          (55 files across 01_Base .. 10_AI)
├── 06_StoredProcedures/               (56 files across 01_System .. 11_Notifications)
├── 07_Triggers/                       (5 files across 01_Inventory .. 03_Audit)
├── 08_Testing/
│   └── Test_Core_SPs_And_Triggers.sql (rollback-wrapped smoke checks)
└── Database_Procedures_Triggers_Documentation.md
```

## 2. Stored Procedure Catalog (`56` Procedures)

| Module | Stored Procedures | Error Range |
|---|---|---|
| **01_System (3)** | `usp_AllocateDocumentNumber`, `usp_ChangeDocumentStatus`, `usp_GetAvailableTransitions` | `51001–51121` |
| **02_Approvals (3)** | `usp_SubmitForApproval`, `usp_ProcessApprovalDecision`, `usp_GetPendingApprovals` | `51201–51219` |
| **03_Inventory (8)** | `usp_PostStockMovement`, `usp_GetAvailableStock`, `usp_ReserveStock`, `usp_ReleaseStockReservation`, `usp_TransferStock`, `usp_PostStockAdjustment`, `usp_PostStockCount`, `usp_CalculateInventoryValuation` | `51301–51362` |
| **04_Purchasing (6)** | `usp_CreatePurchaseOrder`, `usp_SubmitPurchaseOrder`, `usp_ApprovePurchaseOrder`, `usp_PostPurchaseReceiving`, `usp_MatchSupplierInvoice`, `usp_ClosePurchaseOrder` | `51401–51452` |
| **05_Sales (7)** | `usp_CreateSalesOrder`, `usp_CheckCustomerCredit`, `usp_SubmitSalesOrder`, `usp_ConfirmSalesOrder`, `usp_ReserveSalesOrderStock`, `usp_CreateQuotation`, `usp_ConvertQuotationToSalesOrder` | `51501–51562` |
| **06_Production (7)** | `usp_CreateProductionOrder`, `usp_ReleaseProductionOrder`, `usp_CalculateMaterialRequirements`, `usp_ReserveProductionMaterials`, `usp_IssueProductionMaterials`, `usp_RecordProductionOutput`, `usp_CloseProductionOrder` | `51601–51662` |
| **07_QualityControl (6)** | `usp_RecordInspectionResult`, `usp_ReleaseQualityHold`, `usp_QuarantineStock`, `usp_RecordNonConformance`, `usp_CreateReworkOrder`, `usp_PostScrap` | `51701–51751` |
| **09_Finance (7)** | `usp_GenerateJournalEntry`, `usp_PostJournalEntry`, `usp_ReverseJournalEntry`, `usp_PostCustomerPayment`, `usp_PostSupplierPayment`, `usp_CloseFiscalPeriod`, `usp_CalculateTrialBalance` | `51901–51952` |
| **10_HR (5)** | `usp_RecordAttendance`, `usp_ProcessLeaveRequest`, `usp_CalculatePayroll`, `usp_GeneratePayslips`, `usp_PostPayroll` | `51801–51842` |
| **11_Notifications (4)** | `usp_CreateNotification`, `usp_ProcessNotificationRules`, `usp_RecordAuditEvent`, `usp_ArchiveExpiredSessions` | `51961–51981` |

## 3. Trigger Catalog (`5` Immutability Triggers)

| Trigger | Table | Events | Error Codes | Responsibility |
|---|---|---|---|---|
| `trg_StockMovement_PreventUpdateDelete` | `dbo.StockMovement` | `UPDATE, DELETE` | `52001` | Immutable movement history (multi-row safe) |
| `trg_JournalEntry_PreventPostedModification` | `dbo.JournalEntry` | `UPDATE, DELETE` | `52002` | Immutable append-only journal headers (`ReversesJournalEntryId` for corrections) |
| `trg_JournalLine_PreventPostedModification` | `dbo.JournalLine` | `INSERT, UPDATE, DELETE` | `52003–52004` | Blocks all `UPDATE`/`DELETE` and late historical `INSERT`s (> 5s after entry `CreatedAt`) |
| `trg_AuditLogEntry_Immutable` | `dbo.AuditLogEntry` | `UPDATE, DELETE` | `52005` | Immutable ERP audit trail (`SEC-008`) |
| `trg_AuditChangeDetail_Immutable` | `dbo.AuditChangeDetail` | `UPDATE, DELETE` | `52006` | Immutable field-level audit change history (`SEC-008`) |

## 4. Key Schema Mappings & Notes

- **`JournalEntryLine` → `dbo.JournalLine`:** Trigger targets the actual table name.
- **`PaymentAllocation` → `dbo.SalesSettlement` & `dbo.SupplierSettlement`:** Used by `usp_PostCustomerPayment` and `usp_PostSupplierPayment`.
- **`LeaveRequest` → `dbo.LeaveRecord`:** No status/approval columns on `dbo.LeaveRecord`; `usp_ProcessLeaveRequest` validates dates & overlaps and inserts directly. Pair with `usp_SubmitForApproval` if leave approval workflow is required.
- **`CostLayerConsumption` (not present):** `usp_PostStockMovement` decrements `dbo.CostLayer.RemainingQuantity` directly in FIFO order (`ReceivedAt ASC, Id ASC`).
- **`StatusTransition` governance columns:** `RequiredPermissionId` and `ApprovalTypeId` are seeded as `NULL`; `usp_ChangeDocumentStatus` enforces them dynamically once populated.
- **Validation status:** All **56 stored procedures** and **5 triggers** passed static schema validation with **0 errors**.
