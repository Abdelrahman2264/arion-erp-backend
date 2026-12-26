SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_ActiveSessions
AS
SELECT
    s.Id                    AS SessionId,
    s.UserAccountId,
    ua.Email,
    ua.DisplayName,
    s.Platform,
    s.DeviceInfo,
    s.IpAddress,
    s.StartedAt,
    s.LastActivityAt,
    s.ExpiresAt
FROM dbo.Session AS s
INNER JOIN dbo.UserAccount AS ua
    ON ua.Id = s.UserAccountId
   AND ua.IsDeleted = 0
WHERE s.RevokedAt IS NULL
  AND s.ExpiresAt > SYSUTCDATETIME();
GO
