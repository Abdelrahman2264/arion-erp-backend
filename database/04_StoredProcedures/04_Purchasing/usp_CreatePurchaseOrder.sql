-- =============================================================================
-- usp_CreatePurchaseOrder
-- Module: 04_Purchasing
-- Creates a Draft dbo.PurchaseOrder with an atomically allocated PO number.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreatePurchaseOrder
    @SupplierId             BIGINT,
    @FactoryId              BIGINT,
    @WarehouseId            BIGINT,
    @CurrencyId             BIGINT,
    @ExchangeRate           DECIMAL(18,8)   = 1,
    @PaymentTermId          BIGINT,
    @OrderDate              DATE            = NULL,
    @ExpectedDeliveryDate   DATE            = NULL,
    @PurchaseRequisitionId  BIGINT          = NULL,
    @Notes                  NVARCHAR(1000)  = NULL,
    @ActorUserId            BIGINT,
    @PurchaseOrderId        BIGINT          OUTPUT,
    @PoNumber               NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Supplier AS s WHERE s.Id = @SupplierId AND s.IsDeleted = 0 AND s.IsActive = 1)
        THROW 51401, N'Supplier does not exist or is inactive.', 1;

    DECLARE @DocTypeId BIGINT, @DraftStatusId BIGINT;
    SELECT @DocTypeId = dt.Id, @DraftStatusId = sd.Id
    FROM dbo.DocumentType AS dt
    INNER JOIN dbo.StatusDefinition AS sd
        ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Draft' AND sd.IsDeleted = 0
    WHERE dt.Code = N'PurchaseOrder' AND dt.IsDeleted = 0;

    DECLARE @OwnTran BIT = 0, @Val BIGINT, @Num NVARCHAR(60);
    DECLARE @EffDate DATE = ISNULL(@OrderDate, CAST(SYSUTCDATETIME() AS DATE));

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'PurchaseOrder',
            @FiscalYear       = NULL,
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @PoNumber = LEFT(@Num, 30);

        INSERT INTO dbo.PurchaseOrder
            (PoNumber, SupplierId, PurchaseRequisitionId, FactoryId, WarehouseId,
             OrderDate, ExpectedDeliveryDate, CurrencyId, ExchangeRate, PaymentTermId,
             SubtotalAmount, TaxAmount, TotalAmount, TotalAmountBase, RevisionNo,
             StatusDocumentTypeId, StatusId, Notes, IsSimulated, CreatedById)
        VALUES
            (@PoNumber, @SupplierId, @PurchaseRequisitionId, @FactoryId, @WarehouseId,
             @EffDate, @ExpectedDeliveryDate, @CurrencyId, @ExchangeRate, @PaymentTermId,
             0, 0, 0, 0, 1,
             @DocTypeId, @DraftStatusId, @Notes, 0, @ActorUserId);

        SET @PurchaseOrderId = SCOPE_IDENTITY();

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
