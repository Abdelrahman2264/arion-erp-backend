SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_WarrantyStatus
AS
SELECT
    ie.Id                   AS InstalledEquipmentId,
    u.SerialNumber,
    i.ItemCode,
    i.Name                  AS ProductName,
    cc.CustomerNumber,
    cc.LegalName            AS CustomerName,
    pm.WarrantyMonths,
    ie.WarrantyStartDate,
    COALESCE(ie.WarrantyEndDate, DATEADD(MONTH, pm.WarrantyMonths, ie.WarrantyStartDate)) AS EffectiveWarrantyEndDate,
    CASE
        WHEN COALESCE(ie.WarrantyEndDate, DATEADD(MONTH, pm.WarrantyMonths, ie.WarrantyStartDate)) >= CAST(SYSUTCDATETIME() AS DATE)
             THEN CAST(1 AS BIT)
        ELSE CAST(0 AS BIT)
    END                     AS IsInWarranty,
    DATEDIFF(DAY, CAST(SYSUTCDATETIME() AS DATE),
        COALESCE(ie.WarrantyEndDate, DATEADD(MONTH, pm.WarrantyMonths, ie.WarrantyStartDate))) AS DaysRemaining,
    ie.IsActive
FROM dbo.InstalledEquipment AS ie
INNER JOIN dbo.Unit AS u
    ON u.Id = ie.UnitId
   AND u.IsDeleted = 0
INNER JOIN dbo.ProductModel AS pm
    ON pm.Id = u.ProductModelId
   AND pm.IsDeleted = 0
INNER JOIN dbo.Item AS i
    ON i.Id = pm.ItemId
   AND i.IsDeleted = 0
INNER JOIN dbo.CustomerCompany AS cc
    ON cc.Id = ie.CustomerCompanyId
   AND cc.IsDeleted = 0
WHERE ie.IsDeleted = 0
  AND ie.IsSimulated = 0;
GO
