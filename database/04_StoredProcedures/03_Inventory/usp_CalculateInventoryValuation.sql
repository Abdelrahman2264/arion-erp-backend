-- =============================================================================
-- usp_CalculateInventoryValuation
-- Module: 03_Inventory
-- Computes FIFO inventory valuation from remaining dbo.CostLayer balances.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CalculateInventoryValuation
    @ItemId             BIGINT        = NULL,
    @TotalValueBase     DECIMAL(18,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        v.ItemId,
        v.ItemCode,
        v.ItemName,
        SUM(v.RemainingQuantity)  AS TotalRemainingQuantity,
        SUM(v.RemainingValueBase) AS TotalValueBase,
        CAST(CASE WHEN SUM(v.RemainingQuantity) = 0 THEN 0
                  ELSE SUM(v.RemainingValueBase) / SUM(v.RemainingQuantity) END AS DECIMAL(18,4)) AS WeightedAverageCostBase
    FROM dbo.vw_StockValuation AS v
    WHERE @ItemId IS NULL OR v.ItemId = @ItemId
    GROUP BY v.ItemId, v.ItemCode, v.ItemName
    ORDER BY v.ItemCode;

    SELECT @TotalValueBase = ISNULL(SUM(v.RemainingValueBase), 0)
    FROM dbo.vw_StockValuation AS v
    WHERE @ItemId IS NULL OR v.ItemId = @ItemId;
END;
GO
