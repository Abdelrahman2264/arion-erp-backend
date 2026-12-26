-- =============================================================================
-- usp_CreateSalesOrder
-- Module: 05_Sales
-- Creates a Draft dbo.SalesOrder with an allocated order number.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateSalesOrder
    @CustomerCompanyId          BIGINT,
    @CustomerDeliveryAddressId  BIGINT          = NULL,
    @QuotationVersionId         BIGINT          = NULL,
    @OrderType                  NVARCHAR(20)    = N'Standard',
    @SalesRepId                 BIGINT,
    @OwningFactoryId            BIGINT,
    @ProductionFactoryId        BIGINT,
    @CurrencyId                 BIGINT,
    @ExchangeRate               DECIMAL(18,8)   = 1,
    @PaymentTermId              BIGINT,
    @PricesIncludeTax           BIT             = 0,
    @OrderDate                  DATE            = NULL,
    @RequestedDeliveryDate      DATE            = NULL,
    @Notes                      NVARCHAR(1000)  = NULL,
    @ActorUserId                BIGINT,
    @SalesOrderId               BIGINT          OUTPUT,
    @OrderNumber                NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.CustomerCompany WHERE Id = @CustomerCompanyId AND IsDeleted = 0 AND IsActive = 1)
        THROW 51501, N'CustomerCompany does not exist or is inactive.', 1;

    DECLARE @DocTypeId BIGINT, @DraftStatusId BIGINT;
    SELECT @DocTypeId = dt.Id, @DraftStatusId = sd.Id
    FROM dbo.DocumentType AS dt
    INNER JOIN dbo.StatusDefinition AS sd
        ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Draft' AND sd.IsDeleted = 0
    WHERE dt.Code = N'SalesOrder' AND dt.IsDeleted = 0;

    DECLARE @OwnTran BIT = 0, @Val BIGINT, @Num NVARCHAR(60);

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'SalesOrder',
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @OrderNumber = LEFT(@Num, 30);

        INSERT INTO dbo.SalesOrder
            (OrderNumber, CustomerCompanyId, CustomerDeliveryAddressId, QuotationVersionId,
             OrderType, SalesRepId, OwningFactoryId, ProductionFactoryId, OrderDate,
             RequestedDeliveryDate, CurrencyId, ExchangeRate, PaymentTermId, PricesIncludeTax,
             SubtotalAmount, DiscountAmount, TaxAmount, TotalAmount, TotalAmountBase,
             StatusDocumentTypeId, StatusId, Notes, IsSimulated, CreatedById)
        VALUES
            (@OrderNumber, @CustomerCompanyId, @CustomerDeliveryAddressId, @QuotationVersionId,
             @OrderType, @SalesRepId, @OwningFactoryId, @ProductionFactoryId, ISNULL(@OrderDate, CAST(SYSUTCDATETIME() AS DATE)),
             @RequestedDeliveryDate, @CurrencyId, @ExchangeRate, @PaymentTermId, @PricesIncludeTax,
             0, 0, 0, 0, 0,
             @DocTypeId, @DraftStatusId, @Notes, 0, @ActorUserId);

        SET @SalesOrderId = SCOPE_IDENTITY();

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
