SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_FixedAssetRegister
AS
SELECT
    fa.Id                   AS FixedAssetId,
    fa.AssetNumber,
    fa.Name                 AS AssetName,
    ac.Code                 AS AssetCategoryCode,
    ac.Name                 AS AssetCategoryName,
    f.Name                  AS FactoryName,
    cc.Name                 AS CostCenterName,
    fa.CapitalizationType,
    fa.AcquisitionDate,
    fa.DepreciationStartDate,
    fa.DepreciationMethod,
    fa.UsefulLifeMonths,
    fa.CostBase,
    fa.SalvageValue,
    fa.AccumulatedDepreciationBase,
    fa.NetBookValueBase,
    st.StatusCode,
    st.StatusName
FROM dbo.FixedAsset AS fa
INNER JOIN dbo.AssetCategory AS ac
    ON ac.Id = fa.AssetCategoryId
   AND ac.IsDeleted = 0
INNER JOIN dbo.Factory AS f
    ON f.Id = fa.FactoryId
   AND f.IsDeleted = 0
LEFT JOIN dbo.CostCenter AS cc
    ON cc.Id = fa.CostCenterId
   AND cc.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = fa.StatusId
WHERE fa.IsDeleted = 0
  AND fa.IsSimulated = 0;
GO
