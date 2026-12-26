SET NOCOUNT ON;

-- ProductCategory: Cooling or Heating
INSERT INTO dbo.ProductCategory (Code, Name, CreatedById)
SELECT v.Code, v.Name, 1
FROM (VALUES (N'COOLING', N'Cooling'), (N'HEATING', N'Heating')) v (Code, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.ProductCategory x WHERE x.Code = v.Code AND x.IsDeleted = 0);
GO
