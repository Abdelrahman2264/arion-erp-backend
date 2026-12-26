-- =============================================================================
-- usp_RecordNonConformance
-- Module: 07_QualityControl
-- Creates an Open dbo.NonConformanceReport with an allocated NCR number.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RecordNonConformance
    @SourceType         NVARCHAR(30),
    @FactoryId          BIGINT,
    @Quantity           DECIMAL(18,3),
    @DefectSummary      NVARCHAR(1000),
    @InspectionId       BIGINT          = NULL,
    @AssemblyIssueId    BIGINT          = NULL,
    @ItemId             BIGINT          = NULL,
    @UnitId             BIGINT          = NULL,
    @StockBatchId       BIGINT          = NULL,
    @ProductionBatchId  BIGINT          = NULL,
    @SupplierId         BIGINT          = NULL,
    @SeverityLevelId    BIGINT          = NULL,
    @ActorUserId        BIGINT,
    @NcrId              BIGINT          OUTPUT,
    @NcrNumber          NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @DocTypeId BIGINT, @OpenStatusId BIGINT, @Val BIGINT, @Num NVARCHAR(60), @OwnTran BIT = 0;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @DocTypeId = dt.Id, @OpenStatusId = sd.Id
        FROM dbo.DocumentType AS dt
        INNER JOIN dbo.StatusDefinition AS sd ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Open' AND sd.IsDeleted = 0
        WHERE dt.Code = N'NonConformanceReport' AND dt.IsDeleted = 0;

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'NonConformanceReport',
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @NcrNumber = LEFT(@Num, 30);

        INSERT INTO dbo.NonConformanceReport
            (NcrNumber, SourceType, InspectionId, AssemblyIssueId, ItemId, UnitId,
             StockBatchId, ProductionBatchId, SupplierId, FactoryId, Quantity,
             DefectSummary, SeverityLevelId, StatusDocumentTypeId, StatusId, IsSimulated, CreatedById)
        VALUES
            (@NcrNumber, @SourceType, @InspectionId, @AssemblyIssueId, @ItemId, @UnitId,
             @StockBatchId, @ProductionBatchId, @SupplierId, @FactoryId, @Quantity,
             @DefectSummary, @SeverityLevelId, @DocTypeId, @OpenStatusId, 0, @ActorUserId);

        SET @NcrId = SCOPE_IDENTITY();

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
