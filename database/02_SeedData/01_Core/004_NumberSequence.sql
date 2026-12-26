SET NOCOUNT ON;

DECLARE @Number  TABLE (DocType NVARCHAR(50) NOT NULL PRIMARY KEY, Prefix NVARCHAR(20) NOT NULL,
                        Padding TINYINT NOT NULL, ResetPolicy NVARCHAR(10) NOT NULL);

INSERT INTO @Number (DocType, Prefix, Padding, ResetPolicy) VALUES
    (N'ApprovalRequest', N'AP', 6, N'Yearly'),
    (N'Employee', N'EMP', 5, N'None'),
    (N'CustomerCompany', N'CUS', 5, N'None'),
    (N'Supplier', N'SUP', 5, N'None'),
    (N'Lead', N'LD', 6, N'Yearly'),
    (N'Opportunity', N'OP', 6, N'Yearly'),
    (N'Quotation', N'QT', 6, N'Yearly'),
    (N'SalesOrder', N'SO', 6, N'Yearly'),
    (N'OrderChangeRequest', N'OC', 6, N'Yearly'),
    (N'PurchaseRequirement', N'PQ', 6, N'Yearly'),
    (N'PurchaseRequisition', N'RQ', 6, N'Yearly'),
    (N'PurchaseOrder', N'PO', 6, N'Yearly'),
    (N'SupplierReturn', N'SR', 6, N'Yearly'),
    (N'GoodsReceipt', N'GR', 6, N'Yearly'),
    (N'StockIssue', N'SI', 6, N'Yearly'),
    (N'FinishedGoodsReceipt', N'FG', 6, N'Yearly'),
    (N'StockTransfer', N'ST', 6, N'Yearly'),
    (N'StockCount', N'SC', 6, N'Yearly'),
    (N'StockAdjustment', N'SA', 6, N'Yearly'),
    (N'QuarantineCase', N'QN', 6, N'Yearly'),
    (N'ReturnReceipt', N'RR', 6, N'Yearly'),
    (N'ProductionOrder', N'PD', 6, N'Yearly'),
    (N'BatchNumber', N'BT', 6, N'Yearly'),
    (N'AssemblyIssue', N'AS', 6, N'Yearly'),
    (N'ScrapRecord', N'SP', 6, N'Yearly'),
    (N'Inspection', N'IN', 6, N'Yearly'),
    (N'NonConformanceReport', N'NC', 6, N'Yearly'),
    (N'PickList', N'PK', 6, N'Yearly'),
    (N'DeliveryOrder', N'DL', 6, N'Yearly'),
    (N'ReturnShipment', N'RS', 6, N'Yearly'),
    (N'Ticket', N'TK', 6, N'Yearly'),
    (N'SparePartRequest', N'SQ', 6, N'Yearly'),
    (N'CustomerReturn', N'CR', 6, N'Yearly'),
    (N'JournalEntry', N'JE', 6, N'Yearly'),
    (N'SalesInvoice', N'INV', 6, N'Yearly'),
    (N'SupplierInvoice', N'SIV', 6, N'Yearly'),
    (N'Payment', N'PY', 6, N'Yearly'),
    (N'FixedAsset', N'FA', 5, N'None'),
    (N'AssetDisposal', N'AD', 6, N'Yearly'),
    (N'Vacancy', N'VC', 6, N'Yearly'),
    (N'JobOffer', N'JO', 6, N'Yearly'),
    (N'PayrollRun', N'PRN', 6, N'Yearly'),
    (N'Payslip', N'PS', 6, N'Yearly'),
    (N'AiJob', N'JB', 6, N'Yearly');

-- -----------------------------------------------------------------------------

INSERT INTO dbo.NumberSequence (DocumentTypeId, ProductLineId, FiscalYear, Prefix, Padding, NextValue, ResetPolicy, CreatedById)
SELECT dt.Id, NULL,
       CASE v.ResetPolicy WHEN N'Yearly' THEN YEAR(SYSUTCDATETIME()) END,
       v.Prefix, v.Padding, 1, v.ResetPolicy, 1
FROM @Number v
JOIN dbo.DocumentType dt ON dt.Code = v.DocType AND dt.IsDeleted = 0
WHERE NOT EXISTS (SELECT 1 FROM dbo.NumberSequence n
                  WHERE n.DocumentTypeId = dt.Id AND n.ProductLineId IS NULL AND n.IsDeleted = 0
                    AND ISNULL(n.FiscalYear, 0) = ISNULL(CASE v.ResetPolicy WHEN N'Yearly' THEN YEAR(SYSUTCDATETIME()) END, 0))
ORDER BY dt.Id;

-- UnitSerial: one row per product line per year, prefix = ProductLine.SerialPrefix.
-- ProductLine rows are business data, so this inserts nothing on an empty
-- database: re-run this script after product lines have been created.
INSERT INTO dbo.NumberSequence (DocumentTypeId, ProductLineId, FiscalYear, Prefix, Padding, NextValue, ResetPolicy, CreatedById)
SELECT dt.Id, pl.Id, YEAR(SYSUTCDATETIME()), pl.SerialPrefix, 6, 1, N'Yearly', 1
FROM dbo.ProductLine pl
JOIN dbo.DocumentType dt ON dt.Code = N'UnitSerial' AND dt.IsDeleted = 0
WHERE pl.IsDeleted = 0 AND pl.SerialPrefix IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.NumberSequence n
                  WHERE n.DocumentTypeId = dt.Id AND n.ProductLineId = pl.Id
                    AND n.FiscalYear = YEAR(SYSUTCDATETIME()) AND n.IsDeleted = 0);

-- -----------------------------------------------------------------------------

-- NumberSequence: report, do not change
IF EXISTS (SELECT 1 FROM dbo.NumberSequence n
           JOIN dbo.DocumentType dt ON dt.Id = n.DocumentTypeId
           JOIN @Number v ON v.DocType = dt.Code
           WHERE n.IsDeleted = 0 AND n.ProductLineId IS NULL
             AND (n.Prefix <> v.Prefix OR n.Padding <> v.Padding OR n.ResetPolicy <> v.ResetPolicy))
BEGIN
    PRINT N'WARNING: existing NumberSequence rows differ from the seed (not changed). See the result set.';
    SELECT dt.Code AS DocumentType, n.FiscalYear,
           n.Prefix AS ExistingPrefix, v.Prefix AS SeedPrefix,
           n.Padding AS ExistingPadding, v.Padding AS SeedPadding,
           n.ResetPolicy AS ExistingReset, v.ResetPolicy AS SeedReset
    FROM dbo.NumberSequence n
    JOIN dbo.DocumentType dt ON dt.Id = n.DocumentTypeId
    JOIN @Number v ON v.DocType = dt.Code
    WHERE n.IsDeleted = 0 AND n.ProductLineId IS NULL
      AND (n.Prefix <> v.Prefix OR n.Padding <> v.Padding OR n.ResetPolicy <> v.ResetPolicy);
END;

-- -----------------------------------------------------------------------------
GO
