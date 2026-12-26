-- =============================================================================
-- usp_PostScrap
-- Module: 07_QualityControl
-- Records a dbo.ScrapRecord, moves unit/stock to Scrapped status via
-- usp_PostStockMovement, and updates Unit.StockStatusId.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostScrap
    @UnitId                 BIGINT,
    @ProductionOrderId      BIGINT          = NULL,
    @AssemblyIssueId        BIGINT          = NULL,
    @NonConformanceReportId BIGINT          = NULL,
    @ScrapValueBase         DECIMAL(18,2)   = 0,
    @ActorUserId            BIGINT,
    @ScrapRecordId          BIGINT          OUTPUT,
    @ScrapNumber            NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    DECLARE @ItemId BIGINT, @WhId BIGINT, @FromStatusId BIGINT, @ScrapStatusId BIGINT;
    DECLARE @DocTypeId BIGINT, @Val BIGINT, @Num NVARCHAR(60), @MvId BIGINT = NULL, @EffCost DECIMAL(18,4);

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT
            @ItemId       = pm.ItemId,
            @WhId         = u.CurrentWarehouseId,
            @FromStatusId = u.StockStatusId
        FROM dbo.Unit AS u WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.ProductModel AS pm ON pm.Id = u.ProductModelId AND pm.IsDeleted = 0
        WHERE u.Id = @UnitId AND u.IsDeleted = 0;

        IF @ItemId IS NULL THROW 51751, N'Unit does not exist.', 1;

        SELECT @ScrapStatusId = Id FROM dbo.StockStatus WHERE Code = N'Scrapped' AND IsDeleted = 0;
        SELECT @DocTypeId     = Id FROM dbo.DocumentType WHERE Code = N'ScrapRecord' AND IsDeleted = 0;

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'ScrapRecord',
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @ScrapNumber = LEFT(@Num, 30);

        IF @WhId IS NOT NULL AND @FromStatusId IS NOT NULL AND @FromStatusId <> @ScrapStatusId
        BEGIN
            EXEC dbo.usp_PostStockMovement
                @ItemId                = @ItemId,
                @WarehouseId           = @WhId,
                @FromStockStatusId     = @FromStatusId,
                @ToStockStatusId       = @ScrapStatusId,
                @MovementType          = N'Scrap',
                @Quantity              = 1,
                @UnitCostBase          = @ScrapValueBase,
                @SourceDocumentTypeId  = @DocTypeId,
                @SourceRecordId        = @UnitId,
                @ActorUserId           = @ActorUserId,
                @StockMovementId       = @MvId OUTPUT,
                @EffectiveUnitCostBase = @EffCost OUTPUT;
        END

        INSERT INTO dbo.ScrapRecord
            (ScrapNumber, UnitId, ProductionOrderId, AssemblyIssueId, NonConformanceReportId,
             ScrapValueBase, ScrappedAt, StockMovementId, IsSimulated, CreatedById)
        VALUES
            (@ScrapNumber, @UnitId, @ProductionOrderId, @AssemblyIssueId, @NonConformanceReportId,
             @ScrapValueBase, SYSUTCDATETIME(), @MvId, 0, @ActorUserId);

        SET @ScrapRecordId = SCOPE_IDENTITY();

        UPDATE dbo.Unit
        SET StockStatusId = @ScrapStatusId,
            UpdatedAt     = SYSUTCDATETIME(),
            UpdatedById   = @ActorUserId
        WHERE Id = @UnitId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
