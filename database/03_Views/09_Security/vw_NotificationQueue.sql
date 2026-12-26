SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_NotificationQueue
AS
SELECT
    nd.Id                   AS NotificationDeliveryId,
    nd.NotificationId,
    n.RecipientId,
    n.Title,
    n.Severity,
    nd.Channel,
    nd.RecipientAddress,
    nd.TemplateId,
    st.StatusCode,
    st.StatusName,
    nd.AttemptCount,
    nd.LastAttemptAt,
    nd.NextAttemptAt,
    nd.LastError
FROM dbo.NotificationDelivery AS nd
INNER JOIN dbo.Notification AS n
    ON n.Id = nd.NotificationId
   AND n.IsDeleted = 0
INNER JOIN dbo.vw_StatusLookup AS st
    ON st.StatusId = nd.StatusId
WHERE st.StatusCode IN (N'Pending', N'Failed');
GO
