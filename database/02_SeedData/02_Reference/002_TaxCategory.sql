SET NOCOUNT ON;

-- TaxCategory: Standard, Reduced, ZeroRated, Exempt
DECLARE @TaxCategory TABLE (Code NVARCHAR(20) NOT NULL PRIMARY KEY, Name NVARCHAR(60) NOT NULL, SortOrder INT NOT NULL);
INSERT INTO @TaxCategory (Code, Name, SortOrder) VALUES
    (N'Standard', N'Standard', 1), (N'Reduced', N'Reduced', 2), (N'ZeroRated', N'Zero Rated', 3), (N'Exempt', N'Exempt', 4);

INSERT INTO dbo.TaxCategory (Code, Name, CreatedById)
SELECT v.Code, v.Name, 1 FROM @TaxCategory v
WHERE NOT EXISTS (SELECT 1 FROM dbo.TaxCategory x WHERE x.Code = v.Code AND x.IsDeleted = 0)
ORDER BY v.SortOrder;
GO
