SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_StatusHistory
AS
SELECT
    she.Id                  AS StatusHistoryEntryId,
    dt.Code                 AS DocumentTypeCode,
    she.RecordId,
    fs.Code                 AS FromStatusCode,
    fs.Name                 AS FromStatusName,
    ts.Code                 AS ToStatusCode,
    ts.Name                 AS ToStatusName,
    she.ChangedAt,
    she.Reason,
    et.Code                 AS SourceEventTypeCode,
    f.Code                  AS FactoryCode,
    ua.Email                AS ChangedByEmail,
    ua.DisplayName          AS ChangedByName
FROM dbo.StatusHistoryEntry AS she
INNER JOIN dbo.DocumentType AS dt
    ON dt.Id = she.DocumentTypeId
   AND dt.IsDeleted = 0
INNER JOIN dbo.StatusDefinition AS ts
    ON ts.Id = she.ToStatusId
   AND ts.IsDeleted = 0
LEFT JOIN dbo.StatusDefinition AS fs
    ON fs.Id = she.FromStatusId
   AND fs.IsDeleted = 0
LEFT JOIN dbo.EventType AS et
    ON et.Id = she.SourceEventTypeId
   AND et.IsDeleted = 0
LEFT JOIN dbo.Factory AS f
    ON f.Id = she.FactoryId
   AND f.IsDeleted = 0
INNER JOIN dbo.UserAccount AS ua
    ON ua.Id = she.CreatedById
   AND ua.IsDeleted = 0;
GO
