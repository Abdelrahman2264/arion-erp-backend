-- =============================================================================
-- usp_CreateProductionOrder
-- Module: 06_Production
-- Creates a Planned dbo.ProductionOrder with an allocated order number.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateProductionOrder
    @ProductModelId         BIGINT,
    @BomId                  BIGINT,
    @FactoryId              BIGINT,
    @Quantity               DECIMAL(18,3),
    @PlannedStartDate       DATE            = NULL,
    @PlannedEndDate         DATE            = NULL,
    @SalesOrderLineId       BIGINT          = NULL,
    @PlanningRunId          BIGINT          = NULL,
    @SupervisorId           BIGINT          = NULL,
    @Notes                  NVARCHAR(1000)  = NULL,
    @ActorUserId            BIGINT,
    @ProductionOrderId      BIGINT          OUTPUT,
    @ProductionOrderNumber  NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Quantity IS NULL OR @Quantity <= 0
        THROW 51601, N'ProductionOrder Quantity must be greater than zero.', 1;

    DECLARE @DocTypeId BIGINT, @PlannedStatusId BIGINT;
    SELECT @DocTypeId = dt.Id, @PlannedStatusId = sd.Id
    FROM dbo.DocumentType AS dt
    INNER JOIN dbo.StatusDefinition AS sd
        ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Planned' AND sd.IsDeleted = 0
    WHERE dt.Code = N'ProductionOrder' AND dt.IsDeleted = 0;

    DECLARE @OwnTran BIT = 0, @Val BIGINT, @Num NVARCHAR(60);

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'ProductionOrder',
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @ProductionOrderNumber = LEFT(@Num, 30);

        INSERT INTO dbo.ProductionOrder
            (ProductionOrderNumber, SalesOrderLineId, PlanningRunId, ProductModelId, BomId,
             FactoryId, Quantity, PlannedStartDate, PlannedEndDate, SupervisorId,
             CompletedQuantity, ScrappedQuantity, StatusDocumentTypeId, StatusId, Notes,
             IsSimulated, CreatedById)
        VALUES
            (@ProductionOrderNumber, @SalesOrderLineId, @PlanningRunId, @ProductModelId, @BomId,
             @FactoryId, @Quantity, @PlannedStartDate, @PlannedEndDate, @SupervisorId,
             0, 0, @DocTypeId, @PlannedStatusId, @Notes,
             0, @ActorUserId);

        SET @ProductionOrderId = SCOPE_IDENTITY();

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
