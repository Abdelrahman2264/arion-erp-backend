SET NOCOUNT ON;

-- 9. CodeList / CodeValue
--    Lists whose values the dictionary spells out are filled (IsSystemList = 1:
--    application logic depends on the codes). Lists the dictionary only names
--    (reasons, lead source) are created empty (IsSystemList = 0) so the business
--    can add its own values.
-- -----------------------------------------------------------------------------
DECLARE @List TABLE (Code NVARCHAR(50) NOT NULL PRIMARY KEY, Name NVARCHAR(100) NOT NULL,
                     Description NVARCHAR(300) NULL, IsSystemList BIT NOT NULL);
INSERT INTO @List (Code, Name, Description, IsSystemList) VALUES
    (N'TICKET_TYPE',               N'Ticket type',                  N'Ticket.TicketTypeId', 1),
    (N'TICKET_PRIORITY',           N'Ticket priority',              N'Ticket.PriorityId, SlaPolicy.PriorityId', 1),
    (N'OUT_OF_WARRANTY_HANDLING',  N'Out-of-warranty handling',     N'Ticket.OutOfWarrantyHandlingId', 1),
    (N'ACTIVITY_TYPE',             N'Activity type',                N'Activity.ActivityTypeId', 1),
    (N'DISPOSITION',               N'Disposition',                  N'NonConformanceReport.DispositionId, QuarantineCase.ExecutedDispositionId, AssemblyIssue.DecisionId, CustomerReturnLine.DispositionId', 1),
    (N'ASSEMBLY_ISSUE_CATEGORY',   N'Assembly issue category',      N'AssemblyIssue.CategoryId', 1),
    (N'EQUIPMENT_END_REASON',      N'Installed equipment end reason', N'InstalledEquipment.EndReasonId', 1),
    (N'CUSTOMER_RETURN_OUTCOME',   N'Customer return outcome',      N'CustomerReturn.RequestedOutcomeId, ApprovedOutcomeId', 1),
    (N'SUPPLIER_RETURN_OUTCOME',   N'Supplier return outcome',      N'SupplierReturn.RequestedOutcomeId', 1),
    (N'DELIVERY_ACTION',           N'Delivery failure action',      N'DeliveryAttempt.ProposedActionId, ActionTakenId', 1),
    (N'LEAVE_TYPE',                N'Leave type',                   N'LeaveRecord.LeaveTypeId. Unpaid is the only type in the requirements.', 1),
    (N'LEAD_SOURCE',               N'Lead source',                  N'Lead.SourceId', 0),
    (N'LEAD_UNQUALIFIED_REASON',   N'Lead unqualified reason',      N'Lead.UnqualifiedReasonId', 0),
    (N'OPPORTUNITY_LOST_REASON',   N'Opportunity lost reason',      N'Opportunity.LostReasonId', 0),
    (N'QUOTATION_REJECTION_REASON',N'Quotation rejection reason',   N'Quotation.RejectionReasonId', 0),
    (N'SALES_ORDER_CANCEL_REASON', N'Sales order cancel reason',    N'SalesOrder.CancelReasonId', 0),
    (N'REQUISITION_REJECTION_REASON', N'Requisition rejection reason', N'PurchaseRequisition.RejectionReasonId', 0),
    (N'PO_CANCEL_REASON',          N'Purchase order cancel reason', N'PurchaseOrder.CancelReasonId', 0),
    (N'SUPPLIER_DELAY_REASON',     N'Supplier delay reason',        N'SupplierDelayRecord.ReasonId', 0),
    (N'SUPPLIER_RETURN_REASON',    N'Supplier return reason',       N'SupplierReturn.ReasonId', 0),
    (N'STOCK_ADJUSTMENT_REASON',   N'Stock adjustment reason',      N'StockAdjustment.ReasonId', 0),
    (N'DELIVERY_FAILURE_REASON',   N'Delivery failure reason',      N'DeliveryAttempt.FailureReasonId', 0),
    (N'CUSTOMER_RETURN_REASON',    N'Customer return reason',       N'CustomerReturn.ReasonId', 0),
    (N'JOB_REJECTION_REASON',      N'Job application rejection reason', N'JobApplication.RejectionReasonId', 0);

INSERT INTO dbo.CodeList (Code, Name, Description, IsSystemList, CreatedById)
SELECT v.Code, v.Name, v.Description, v.IsSystemList, 1
FROM @List v
WHERE NOT EXISTS (SELECT 1 FROM dbo.CodeList x WHERE x.Code = v.Code AND x.IsDeleted = 0);

DECLARE @Value TABLE (ListCode NVARCHAR(50) NOT NULL, Code NVARCHAR(50) NOT NULL, Name NVARCHAR(150) NOT NULL,
                      SortOrder INT NOT NULL, PRIMARY KEY (ListCode, Code));
INSERT INTO @Value (ListCode, Code, Name, SortOrder) VALUES
    (N'TICKET_TYPE', N'Repair', N'Repair', 1), (N'TICKET_TYPE', N'Installation', N'Installation', 2),
    (N'TICKET_TYPE', N'Complaint', N'Complaint', 3), (N'TICKET_TYPE', N'GeneralInquiry', N'General inquiry', 4),
    (N'TICKET_PRIORITY', N'Critical', N'Critical', 1), (N'TICKET_PRIORITY', N'High', N'High', 2),
    (N'TICKET_PRIORITY', N'Medium', N'Medium', 3), (N'TICKET_PRIORITY', N'Low', N'Low', 4),
    (N'OUT_OF_WARRANTY_HANDLING', N'PaidService', N'Paid service', 1), (N'OUT_OF_WARRANTY_HANDLING', N'Rejected', N'Rejected', 2),
    (N'ACTIVITY_TYPE', N'Call', N'Call', 1), (N'ACTIVITY_TYPE', N'Meeting', N'Meeting', 2), (N'ACTIVITY_TYPE', N'Email', N'Email', 3),
    (N'DISPOSITION', N'Release', N'Release', 1), (N'DISPOSITION', N'AcceptWithDeviation', N'Accept with deviation', 2),
    (N'DISPOSITION', N'Rework', N'Rework', 3), (N'DISPOSITION', N'ReplaceComponent', N'Replace component', 4),
    (N'DISPOSITION', N'ReturnToSupplier', N'Return to supplier', 5), (N'DISPOSITION', N'Scrap', N'Scrap', 6),
    (N'DISPOSITION', N'Restock', N'Restock', 7),
    (N'ASSEMBLY_ISSUE_CATEGORY', N'DefectiveComponent', N'Defective component', 1),
    (N'ASSEMBLY_ISSUE_CATEGORY', N'DamagedUnit', N'Damaged unit', 2), (N'ASSEMBLY_ISSUE_CATEGORY', N'ProcessError', N'Process error', 3),
    (N'EQUIPMENT_END_REASON', N'Returned', N'Returned', 1), (N'EQUIPMENT_END_REASON', N'Replaced', N'Replaced', 2),
    (N'EQUIPMENT_END_REASON', N'Void', N'Void', 3),
    (N'CUSTOMER_RETURN_OUTCOME', N'CreditNote', N'Credit note', 1), (N'CUSTOMER_RETURN_OUTCOME', N'Refund', N'Refund', 2),
    (N'CUSTOMER_RETURN_OUTCOME', N'Replacement', N'Replacement', 3), (N'CUSTOMER_RETURN_OUTCOME', N'Repair', N'Repair', 4),
    (N'SUPPLIER_RETURN_OUTCOME', N'Replacement', N'Replacement', 1), (N'SUPPLIER_RETURN_OUTCOME', N'CreditNote', N'Credit note', 2),
    (N'DELIVERY_ACTION', N'Reschedule', N'Reschedule', 1), (N'DELIVERY_ACTION', N'ReturnToWarehouse', N'Return to warehouse', 2),
    (N'LEAVE_TYPE', N'Unpaid', N'Unpaid leave', 1);

INSERT INTO dbo.CodeValue (CodeListId, Code, Name, SortOrder, CreatedById)
SELECT l.Id, v.Code, v.Name, v.SortOrder, 1
FROM @Value v
JOIN dbo.CodeList l ON l.Code = v.ListCode AND l.IsDeleted = 0
WHERE NOT EXISTS (SELECT 1 FROM dbo.CodeValue x WHERE x.CodeListId = l.Id AND x.Code = v.Code AND x.IsDeleted = 0)
ORDER BY l.Id, v.SortOrder;
GO
