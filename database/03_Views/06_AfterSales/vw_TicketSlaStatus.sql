SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_TicketSlaStatus
AS
SELECT
    ts.Id                   AS TicketSlaId,
    t.Id                    AS TicketId,
    t.TicketNumber,
    pr.Name                 AS PriorityName,
    sp.ResponseMinutes,
    sp.ResolutionMinutes,
    sp.WarningPercent,
    ts.ResponseDueAt,
    ts.RespondedAt,
    ts.ResponseState,
    ts.ResolutionDueAt,
    ts.ResolvedAt,
    ts.ResolutionState,
    CASE
        WHEN ts.ResponseState = N'Breached' OR ts.ResolutionState = N'Breached' THEN N'Breached'
        WHEN ts.ResponseState = N'Warning'  OR ts.ResolutionState = N'Warning'  THEN N'Warning'
        ELSE N'OK'
    END                     AS OverallSlaFlag
FROM dbo.TicketSla AS ts
INNER JOIN dbo.Ticket AS t
    ON t.Id = ts.TicketId
   AND t.IsDeleted = 0
   AND t.IsSimulated = 0
INNER JOIN dbo.SlaPolicy AS sp
    ON sp.Id = ts.SlaPolicyId
   AND sp.IsDeleted = 0
LEFT JOIN dbo.CodeValue AS pr
    ON pr.Id = sp.PriorityId
   AND pr.IsDeleted = 0
WHERE ts.IsDeleted = 0;
GO
