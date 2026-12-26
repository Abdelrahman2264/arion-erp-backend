# Module map

Every table belongs to exactly one module. Total: 244 tables.

| Module | Tables |
|---|---|
| Identity | 17 |
| MasterData | 22 |
| Platform | 27 |
| Finance | 31 |
| Purchasing | 21 |
| Inventory | 19 |
| Sales | 19 |
| CRM | 5 |
| Production | 10 |
| Planning | 21 |
| QualityControl | 11 |
| Delivery | 9 |
| HR | 20 |
| Support | 12 |

## Identity (17)

- UserAccount
- Credential
- Session
- RefreshToken
- ActivationToken
- OneTimeCode
- Role
- RoleInclusion
- Permission
- RolePermission
- AppModule
- UserScope
- UserFactoryAccess
- ActivationTokenArchive
- OneTimeCodeArchive
- RefreshTokenArchive
- SessionArchive

## MasterData (22) [x]

- Address
- CodeList
- CodeValue
- Currency
- ExchangeRate
- PaymentTerm
- Region
- TaxCategory
- TaxStatus
- TaxCode
- TaxRate
- TaxDeterminationRule
- WithholdingTaxCode
- UnitOfMeasure
- Item
- ProductCategory
- ProductLine
- ProductModel
- Company
- Factory
- Department
- BusinessLimit

## Platform (27)

- Attachment
- AttachmentLink
- SystemSetting
- DocumentType
- NumberSequence
- StatusDefinition
- StatusTransition
- StatusHistoryEntry
- EventType
- ApprovalType
- ApprovalTier
- ApprovalRequest
- ApprovalStep
- SodRule
- NotificationTemplate
- NotificationRule
- NotificationRuleRecipient
- Notification
- NotificationPreference
- NotificationDelivery
- Dashboard
- DashboardWidget
- ReportDefinition
- SavedView
- AuditLogEntry
- AuditChangeDetail
- ErrorLogEntry

## Finance (31)

- Account
- BankAccount
- BankStatement
- StatementLine
- StatementMatch
- StatementSignOff
- BankReconciliation
- ReconciliationItem
- PostingRule
- PostingRuleLine
- JournalEntry
- JournalLine
- FiscalPeriod
- PeriodClosing
- Budget
- BudgetLine
- CostCenter
- AllocationRule
- AllocationRuleLine
- AssetCategory
- FixedAsset
- AssetDisposal
- DepreciationRun
- DepreciationLine
- RevaluationRun
- RevaluationLine
- TaxLedgerEntry
- WithholdingCertificate
- Payment
- SalesSettlement
- SupplierSettlement

## Purchasing (21)

- Supplier
- SupplierAddress
- SupplierContact
- SupplierItem
- SupplierScore
- SupplierDelayRecord
- PurchaseRequirement
- PurchaseSuggestion
- PurchaseRequisition
- PurchaseRequisitionLine
- PurchaseOrder
- PurchaseOrderLine
- PoRevision
- PoShipment
- GoodsReceipt
- GoodsReceiptLine
- SupplierInvoice
- SupplierInvoiceLine
- ThreeWayMatchResult
- SupplierReturn
- SupplierReturnLine

## Inventory (19)

- Warehouse
- StorageLocation
- StockStatus
- StockBatch
- StockBalance
- StockMovement
- CostLayer
- Reservation
- StockLevelPolicy
- StockCount
- StockCountLine
- StockAdjustment
- StockAdjustmentLine
- StockTransfer
- StockTransferLine
- StockIssue
- StockIssueLine
- PickList
- PickListLine

## Sales (19)

- CustomerCompany
- CustomerContact
- CustomerDeliveryAddress
- PriceList
- PriceLine
- Quotation
- QuotationVersion
- QuotationLine
- SalesOrder
- SalesOrderLine
- OrderChangeRequest
- OrderChangeLine
- CreditCheck
- SalesInvoice
- SalesInvoiceLine
- CustomerReturn
- CustomerReturnLine
- ReturnReceipt
- ReturnReceiptLine

## CRM (5)

- PipelineStage
- Lead
- Opportunity
- OpportunityRequirement
- Activity

## Production (10)

- Bom
- BomLine
- ProductionOrder
- ProductionBatch
- BatchCost
- Unit
- AssemblyIssue
- MaterialConsumption
- FinishedGoodsReceipt
- FinishedGoodsReceiptLine

## Planning (21)

- PlanningRun
- MaterialRequirement
- ModelLeadTime
- MonthlySalesHistory
- SeasonalPattern
- ForecastRun
- ForecastValue
- ForecastOverride
- ForecastAlert
- AiModel
- AiModelVersion
- AiJob
- TrainingDataset
- ConfusionMatrixCell
- EvaluationMetric
- RiskScore
- RiskFactor
- RiskAlert
- FaultFeatureRow
- FaultPattern
- FaultPrediction

## QualityControl (11)

- DefectType
- SeverityLevel
- InspectionChecklist
- ChecklistPoint
- Inspection
- InspectionLine
- NonConformanceReport
- DefectRecord
- ReworkCycle
- ScrapRecord
- QuarantineCase

## Delivery (9)

- Carrier
- VehicleType
- Vehicle
- Driver
- DeliveryOrder
- DeliveryLine
- DeliveryAttempt
- ProofOfDelivery
- ReturnShipment

## HR (20)

- Position
- Candidate
- Vacancy
- JobApplication
- JobOffer
- Employee
- AttendanceRecord
- LeaveRecord
- SalaryStructure
- SalaryComponent
- PayComponentType
- PayrollRuleSet
- TaxBracket
- InsuranceRate
- OvertimeMultiplier
- PayrollRun
- PayrollLine
- PayrollLineItem
- PayrollAdjustment
- Payslip

## Support (12)

- TechnicianProfile
- InstalledEquipment
- SlaPolicy
- Ticket
- TicketAssignment
- TicketComment
- TicketEscalation
- TicketRating
- TicketSla
- TicketPartUsed
- SparePartRequest
- SparePartRequestLine
