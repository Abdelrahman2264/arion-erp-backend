SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_AuditTrail
AS
SELECT
    al.Id                   AS AuditLogEntryId,
    al.OccurredAt,
    et.Code                 AS EventTypeCode,
    et.Name                 AS EventTypeName,
    dt.Code                 AS DocumentTypeCode,
    al.RecordId,
    al.Outcome,
    al.Platform,
    al.IpAddress,
    al.Summary,
    f.Code                  AS FactoryCode,
    actor.Email             AS ActorEmail,
    actor.DisplayName       AS ActorDisplayName,
    tgt.Email               AS TargetUserEmail,
    al.SessionId
FROM dbo.AuditLogEntry AS al
INNER JOIN dbo.EventType AS et
    ON et.Id = al.EventTypeId
   AND et.IsDeleted = 0
INNER JOIN dbo.UserAccount AS actor
    ON actor.Id = al.CreatedById
   AND actor.IsDeleted = 0
LEFT JOIN dbo.DocumentType AS dt
    ON dt.Id = al.DocumentTypeId
   AND dt.IsDeleted = 0
LEFT JOIN dbo.Factory AS f
    ON f.Id = al.FactoryId
   AND f.IsDeleted = 0
LEFT JOIN dbo.UserAccount AS tgt
    ON tgt.Id = al.TargetUserAccountId
   AND tgt.IsDeleted = 0;
GO
