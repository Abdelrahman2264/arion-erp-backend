SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_TechnicianWorkload
AS
SELECT
    tp.Id                   AS TechnicianProfileId,
    e.Id                    AS EmployeeId,
    e.EmployeeNumber,
    e.FullName              AS TechnicianName,
    f.Name                  AS FactoryName,
    tp.AvailabilityStatus,
    tp.MaxOpenTickets,
    COUNT(CASE WHEN st.IsTerminal = 0 THEN t.Id END) AS OpenTicketCount,
    tp.MaxOpenTickets - COUNT(CASE WHEN st.IsTerminal = 0 THEN t.Id END) AS RemainingCapacity
FROM dbo.TechnicianProfile AS tp
INNER JOIN dbo.Employee AS e
    ON e.Id = tp.EmployeeId
   AND e.IsDeleted = 0
   AND e.IsSimulated = 0
INNER JOIN dbo.Factory AS f
    ON f.Id = e.FactoryId
   AND f.IsDeleted = 0
LEFT JOIN dbo.TicketAssignment AS ta
    ON ta.TechnicianProfileId = tp.Id
   AND ta.IsCurrent = 1
   AND ta.IsDeleted = 0
LEFT JOIN dbo.Ticket AS t
    ON t.Id = ta.TicketId
   AND t.IsDeleted = 0
   AND t.IsSimulated = 0
LEFT JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = t.StatusId
WHERE tp.IsDeleted = 0
  AND tp.IsSimulated = 0
  AND tp.IsActive = 1
GROUP BY
    tp.Id, e.Id, e.EmployeeNumber, e.FullName, f.Name,
    tp.AvailabilityStatus, tp.MaxOpenTickets;
GO
