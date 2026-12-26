SET NOCOUNT ON;

DECLARE @Module  TABLE (Code NVARCHAR(20) NOT NULL PRIMARY KEY, Name NVARCHAR(100) NOT NULL, SortOrder INT NOT NULL);

INSERT INTO @Module (Code, Name, SortOrder) VALUES
    (N'CRM', N'Customer Relationship', 1),
    (N'SALES', N'Sales', 2),
    (N'PLANNING', N'Planning', 3),
    (N'PROCUREMENT', N'Procurement', 4),
    (N'INVENTORY', N'Inventory', 5),
    (N'PRODUCTION', N'Production', 6),
    (N'QUALITY', N'Quality', 7),
    (N'LOGISTICS', N'Logistics', 8),
    (N'SERVICE', N'After-Sales Service', 9),
    (N'FINANCE', N'Finance', 10),
    (N'HR', N'Human Resources', 11),
    (N'AI', N'AI and Forecasting', 12),
    (N'PLATFORM', N'Platform', 13);

-- Document types: Seq is the fixed DocumentType.Id (HasStatusLifecycle = 1 when the document has statuses below).
-- Employee, Supplier, ScrapRecord, JournalEntry, Payslip, BatchNumber and
-- UnitSerial have no status life cycle: they exist for numbering/attachments.

INSERT INTO dbo.AppModule (Code, Name, SortOrder, CreatedById)
SELECT v.Code, v.Name, v.SortOrder, 1
FROM @Module v
WHERE NOT EXISTS (SELECT 1 FROM dbo.AppModule m WHERE m.Code = v.Code AND m.IsDeleted = 0)
ORDER BY v.SortOrder;

-- -----------------------------------------------------------------------------

UPDATE m
SET m.SortOrder = v.SortOrder, m.IsActive = 1, m.UpdatedAt = SYSUTCDATETIME(), m.UpdatedById = 1
FROM dbo.AppModule m
JOIN @Module v ON v.Code = m.Code
WHERE m.IsDeleted = 0 AND (m.SortOrder <> v.SortOrder OR m.IsActive = 0);
GO
