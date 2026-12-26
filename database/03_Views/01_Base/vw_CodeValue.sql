SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_CodeValue
AS
SELECT
    cl.Code         AS CodeListCode,
    cl.Name         AS CodeListName,
    cv.Id           AS CodeValueId,
    cv.Code         AS Code,
    cv.Name         AS Name,
    cv.SortOrder,
    cv.IsActive
FROM dbo.CodeValue AS cv
INNER JOIN dbo.CodeList AS cl
    ON cl.Id = cv.CodeListId
   AND cl.IsDeleted = 0
WHERE cv.IsDeleted = 0;
GO
