-- =============================================================================
-- usp_GenerateJournalEntry
-- Module: 09_Finance
-- Resolves active dbo.PostingRule / dbo.PostingRuleLine for an EventType and
-- SourceDocumentType, returning balanced debit/credit preview lines.
-- Caller passes these lines (or persists them) through usp_PostJournalEntry.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GenerateJournalEntry
    @EventTypeCode          NVARCHAR(100),
    @SourceDocumentTypeCode NVARCHAR(50),
    @EntryDate              DATE            = NULL,
    @AmountBase             DECIMAL(18,2),
    @ConditionCode          NVARCHAR(50)    = NULL,
    @PostingRuleId          BIGINT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @AmountBase IS NULL OR @AmountBase <= 0
        THROW 51901, N'AmountBase must be greater than zero.', 1;

    DECLARE @EffDate DATE = ISNULL(@EntryDate, CAST(SYSUTCDATETIME() AS DATE));

    SELECT TOP (1) @PostingRuleId = pr.Id
    FROM dbo.PostingRule AS pr
    INNER JOIN dbo.EventType AS et ON et.Id = pr.EventTypeId AND et.IsDeleted = 0
    INNER JOIN dbo.DocumentType AS dt ON dt.Id = pr.SourceDocumentTypeId AND dt.IsDeleted = 0
    WHERE et.Code = @EventTypeCode
      AND dt.Code = @SourceDocumentTypeCode
      AND ((@ConditionCode IS NULL AND pr.ConditionCode IS NULL) OR pr.ConditionCode = @ConditionCode)
      AND pr.EffectiveFrom <= @EffDate
      AND (pr.EffectiveTo IS NULL OR pr.EffectiveTo >= @EffDate)
      AND pr.IsDeleted = 0
      AND pr.IsActive = 1
    ORDER BY pr.EffectiveFrom DESC, pr.Id DESC;

    IF @PostingRuleId IS NULL
        THROW 51902, N'No active PostingRule found for the specified EventType, DocumentType, and date.', 1;

    SELECT
        prl.Id                  AS PostingRuleLineId,
        prl.Side,
        COALESCE(prl.AccountId, sa.Id) AS AccountId,
        COALESCE(a.AccountCode, sa.AccountCode) AS AccountCode,
        prl.AmountSource,
        prl.CostCenterSource,
        CASE WHEN prl.Side = N'Debit'  THEN @AmountBase ELSE 0 END AS DebitBase,
        CASE WHEN prl.Side = N'Credit' THEN @AmountBase ELSE 0 END AS CreditBase,
        prl.Description
    FROM dbo.PostingRuleLine AS prl
    LEFT JOIN dbo.Account AS a
        ON a.Id = prl.AccountId AND a.IsDeleted = 0
    LEFT JOIN dbo.Account AS sa
        ON prl.AccountId IS NULL AND sa.SystemRole = prl.AccountSystemRole AND sa.IsDeleted = 0
    WHERE prl.PostingRuleId = @PostingRuleId
      AND prl.IsDeleted = 0
    ORDER BY prl.Id;
END;
GO
