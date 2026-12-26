SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_CurrentPriceList
AS
SELECT
    pl.Id                   AS PriceListId,
    pl.Name                 AS PriceListName,
    pl.PricesIncludeTax,
    pm.Id                   AS ProductModelId,
    i.Id                    AS ItemId,
    i.ItemCode,
    i.Name                  AS ItemName,
    pline.Code              AS ProductLineCode,
    pline.Name              AS ProductLineName,
    pm.SizeDescription,
    cur.Code                AS CurrencyCode,
    line.UnitPrice
FROM dbo.PriceList AS pl
INNER JOIN dbo.PriceLine AS line
    ON line.PriceListId = pl.Id
   AND line.IsDeleted = 0
INNER JOIN dbo.ProductModel AS pm
    ON pm.Id = line.ProductModelId
   AND pm.IsDeleted = 0
   AND pm.IsSimulated = 0
INNER JOIN dbo.Item AS i
    ON i.Id = pm.ItemId
   AND i.IsDeleted = 0
   AND i.IsSimulated = 0
INNER JOIN dbo.ProductLine AS pline
    ON pline.Id = pm.ProductLineId
   AND pline.IsDeleted = 0
INNER JOIN dbo.Currency AS cur
    ON cur.Id = line.CurrencyId
   AND cur.IsDeleted = 0
WHERE pl.IsDeleted = 0
  AND pl.IsSimulated = 0
  AND pl.IsDefault = 1
  AND pl.IsActive = 1;
GO
