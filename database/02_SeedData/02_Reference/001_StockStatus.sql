SET NOCOUNT ON;

-- StockStatus: "Reserved is not a status: reservations are derived."
DECLARE @StockStatus TABLE (Code NVARCHAR(20) NOT NULL PRIMARY KEY, Name NVARCHAR(60) NOT NULL, SortOrder INT NOT NULL,
                            IsAvailableForPlanning BIT NOT NULL, IsPhysicalStock BIT NOT NULL);
INSERT INTO @StockStatus (Code, Name, SortOrder, IsAvailableForPlanning, IsPhysicalStock) VALUES
    (N'QualityHold',   N'Quality Hold',   1, 0, 1),
    (N'Available',     N'Available',      2, 1, 1),
    (N'WIP',           N'Work in Progress', 3, 0, 1),
    (N'FinishedGoods', N'Finished Goods', 4, 1, 1),
    (N'Quarantine',    N'Quarantine',     5, 0, 1),
    (N'Scrapped',      N'Scrapped',       6, 0, 0);

INSERT INTO dbo.StockStatus (Code, Name, SortOrder, IsAvailableForPlanning, IsPhysicalStock, CreatedById)
SELECT v.Code, v.Name, v.SortOrder, v.IsAvailableForPlanning, v.IsPhysicalStock, 1
FROM @StockStatus v
WHERE NOT EXISTS (SELECT 1 FROM dbo.StockStatus x WHERE x.Code = v.Code AND x.IsDeleted = 0)
ORDER BY v.SortOrder;
GO
