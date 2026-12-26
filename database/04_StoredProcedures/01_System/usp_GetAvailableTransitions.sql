-- =============================================================================
-- usp_GetAvailableTransitions
-- Module: 01_System
-- Returns allowed outgoing status transitions for a DocumentType + current status.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetAvailableTransitions
    @DocumentTypeCode   NVARCHAR(50),
    @CurrentStatusCode  NVARCHAR(40)
AS
BEGIN
    SET NOCOUNT ON;

    IF @DocumentTypeCode IS NULL OR @CurrentStatusCode IS NULL
        THROW 51121, N'DocumentTypeCode and CurrentStatusCode are required.', 1;

    SELECT
        st.Id               AS TransitionId,
        fs.Code             AS FromStatusCode,
        fs.Name             AS FromStatusName,
        ts.Id               AS ToStatusId,
        ts.Code             AS ToStatusCode,
        ts.Name             AS ToStatusName,
        ts.IsTerminal       AS ToIsTerminal,
        st.RequiresReason,
        st.RequiredPermissionId,
        p.Code              AS RequiredPermissionCode,
        st.ApprovalTypeId,
        atp.Code            AS ApprovalTypeCode
    FROM dbo.DocumentType AS dt
    INNER JOIN dbo.StatusDefinition AS fs
        ON fs.DocumentTypeId = dt.Id
       AND fs.Code = @CurrentStatusCode
       AND fs.IsDeleted = 0
    INNER JOIN dbo.StatusTransition AS st
        ON st.DocumentTypeId = dt.Id
       AND st.FromStatusId = fs.Id
       AND st.IsDeleted = 0
       AND st.IsActive = 1
    INNER JOIN dbo.StatusDefinition AS ts
        ON ts.Id = st.ToStatusId
       AND ts.IsDeleted = 0
       AND ts.IsActive = 1
    LEFT JOIN dbo.Permission AS p
        ON p.Id = st.RequiredPermissionId
       AND p.IsDeleted = 0
    LEFT JOIN dbo.ApprovalType AS atp
        ON atp.Id = st.ApprovalTypeId
       AND atp.IsDeleted = 0
    WHERE dt.Code = @DocumentTypeCode
      AND dt.IsDeleted = 0
    ORDER BY ts.SortOrder, ts.Code;
END;
GO
