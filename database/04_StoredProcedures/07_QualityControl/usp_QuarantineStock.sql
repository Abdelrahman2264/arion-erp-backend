-- =============================================================================
-- usp_QuarantineStock
-- Module: 07_QualityControl
-- Moves stock into Quarantine status and opens a dbo.QuarantineCase record.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_QuarantineStock
    @ItemId                 BIGINT,
    @WarehouseId            BIGINT,
    @FactoryId              BIGINT,
    @FromStockStatusCode    NVARCHAR(20),
    @StockBatchId           BIGINT          = NULL,
    @UnitId                 BIGINT          = NULL,
    @Quantity               DECIMAL(18,3),
    @SourceType             NVARCHAR(30)    = N'Inspection',
    @NonConformanceReportId BIGINT          = NULL,
    @ActorUserId            BIGINT,
    @QuarantineCaseId       BIGINT          OUTPUT,
    @CaseNumber             NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @FromId BIGINT, @QuarId BIGINT, @QcDocTypeId BIGINT, @OpenStatusId BIGINT;
    DECLARE @Val BIGINT, @Num NVARCHAR(60), @MvId BIGINT, @EffCost DECIMAL(18,4);

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @FromId = Id FROM dbo.StockStatus WHERE Code = @FromStockStatusCode AND IsDeleted = 0;
        SELECT @QuarId = Id FROM dbo.StockStatus WHERE Code = N'Quarantine' AND IsDeleted = 0;
        IF @FromId IS NULL OR @QuarId IS NULL THROW 51721, N'Invalid stock status code.', 1;

        SELECT @QcDocTypeId = dt.Id, @OpenStatusId = sd.Id
        FROM dbo.DocumentType AS dt
        INNER JOIN dbo.StatusDefinition AS sd ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Open' AND sd.IsDeleted = 0
        WHERE dt.Code = N'QuarantineCase' AND dt.IsDeleted = 0;

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'QuarantineCase',
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @CaseNumber = LEFT(@Num, 30);

        INSERT INTO dbo.QuarantineCase
            (CaseNumber, SourceType, NonConformanceReportId, ItemId, StockBatchId, UnitId,
             WarehouseId, FactoryId, Quantity, StatusDocumentTypeId, StatusId, IsSimulated, CreatedById)
        VALUES
            (@CaseNumber, @SourceType, @NonConformanceReportId, @ItemId, @StockBatchId, @UnitId,
             @WarehouseId, @FactoryId, @Quantity, @QcDocTypeId, @OpenStatusId, 0, @ActorUserId);

        SET @QuarantineCaseId = SCOPE_IDENTITY();

        EXEC dbo.usp_PostStockMovement
            @ItemId                = @ItemId,
            @WarehouseId           = @WarehouseId,
            @StockBatchId          = @StockBatchId,
            @FromStockStatusId     = @FromId,
            @ToStockStatusId       = @QuarId,
            @MovementType          = N'Quarantine',
            @Quantity              = @Quantity,
            @SourceDocumentTypeId  = @QcDocTypeId,
            @SourceRecordId        = @QuarantineCaseId,
            @ActorUserId           = @ActorUserId,
            @StockMovementId       = @MvId OUTPUT,
            @EffectiveUnitCostBase = @EffCost OUTPUT;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
