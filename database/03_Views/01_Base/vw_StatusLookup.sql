SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_StatusLookup
AS
SELECT
    dt.Code         AS DocumentTypeCode,
    dt.Name         AS DocumentTypeName,
    sd.Id           AS StatusId,
    sd.Code         AS StatusCode,
    sd.Name         AS StatusName,
    sd.SortOrder,
    sd.IsInitial,
    sd.IsTerminal,
    sd.IsActive
FROM dbo.StatusDefinition AS sd
INNER JOIN dbo.DocumentType AS dt
    ON dt.Id = sd.DocumentTypeId
   AND dt.IsDeleted = 0
WHERE sd.IsDeleted = 0;
GO
