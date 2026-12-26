SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_TicketOverview
AS
SELECT
    t.Id                    AS TicketId,
    t.TicketNumber,
    t.Subject,
    t.Channel,
    t.WarrantyResult,
    t.ReopenedCount,
    t.ClosedAt,
    t.CustomerCompanyId,
    cc.LegalName            AS CustomerName,
    t.InstalledEquipmentId,
    u.SerialNumber          AS EquipmentSerialNumber,
    tt.Name                 AS TicketTypeName,
    pr.Name                 AS PriorityName,
    st.StatusCode,
    st.StatusName,
    tp.Id                   AS TechnicianProfileId,
    e.FullName              AS AssignedTechnicianName,
    ta.AssignedAt
FROM dbo.Ticket AS t
INNER JOIN dbo.CustomerCompany AS cc
    ON cc.Id = t.CustomerCompanyId
   AND cc.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = t.StatusId
LEFT JOIN dbo.InstalledEquipment AS ie
    ON ie.Id = t.InstalledEquipmentId
   AND ie.IsDeleted = 0
LEFT JOIN dbo.Unit AS u
    ON u.Id = ie.UnitId
   AND u.IsDeleted = 0
LEFT JOIN dbo.CodeValue AS tt
    ON tt.Id = t.TicketTypeId
   AND tt.IsDeleted = 0
LEFT JOIN dbo.CodeValue AS pr
    ON pr.Id = t.PriorityId
   AND pr.IsDeleted = 0
LEFT JOIN dbo.TicketAssignment AS ta
    ON ta.TicketId = t.Id
   AND ta.IsCurrent = 1
   AND ta.IsDeleted = 0
LEFT JOIN dbo.TechnicianProfile AS tp
    ON tp.Id = ta.TechnicianProfileId
   AND tp.IsDeleted = 0
LEFT JOIN dbo.Employee AS e
    ON e.Id = tp.EmployeeId
   AND e.IsDeleted = 0
WHERE t.IsDeleted = 0
  AND t.IsSimulated = 0;
GO
