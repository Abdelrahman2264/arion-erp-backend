-- =============================================================================
-- usp_CalculateMaterialRequirements
-- Module: 06_Production
-- Explodes a Bom against a SalesOrderLine quantity and inserts/returns
-- dbo.MaterialRequirement rows comparing against current available stock.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CalculateMaterialRequirements
    @PlanningRunId      BIGINT,
    @SalesOrderLineId   BIGINT,
    @BomId              BIGINT,
    @RequiredQuantity   DECIMAL(18,3),
    @RequiredByDate     DATE          = NULL,
    @ActorUserId        BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @RequiredQuantity IS NULL OR @RequiredQuantity <= 0
        THROW 51621, N'RequiredQuantity must be greater than zero.', 1;

    DECLARE @OwnTran BIT = 0;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        INSERT INTO dbo.MaterialRequirement
            (PlanningRunId, SalesOrderLineId, BomId, ComponentItemId, UnitOfMeasureId,
             RequiredQuantity, AvailableQuantity, ReservedQuantity, ShortageQuantity,
             RequiredByDate, CreatedById)
        SELECT
            @PlanningRunId,
            @SalesOrderLineId,
            @BomId,
            bl.ComponentItemId,
            bl.UnitOfMeasureId,
            bl.QuantityPerUnit * @RequiredQuantity,
            ISNULL(sa.AvailQty, 0),
            ISNULL(sa.ResQty, 0),
            CASE
                WHEN (bl.QuantityPerUnit * @RequiredQuantity) > ISNULL(sa.AvailQty, 0)
                THEN (bl.QuantityPerUnit * @RequiredQuantity) - ISNULL(sa.AvailQty, 0)
                ELSE 0
            END,
            @RequiredByDate,
            @ActorUserId
        FROM dbo.BomLine AS bl
        LEFT JOIN (
            SELECT
                av.ItemId,
                SUM(av.AvailableQuantity) AS AvailQty,
                SUM(av.ReservedQuantity)  AS ResQty
            FROM dbo.vw_StockAvailability AS av
            GROUP BY av.ItemId
        ) AS sa ON sa.ItemId = bl.ComponentItemId
        WHERE bl.BomId = @BomId
          AND bl.IsDeleted = 0;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
