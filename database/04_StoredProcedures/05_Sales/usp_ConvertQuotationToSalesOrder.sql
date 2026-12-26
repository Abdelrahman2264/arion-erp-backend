-- =============================================================================
-- usp_ConvertQuotationToSalesOrder
-- Module: 05_Sales
-- Converts an Accepted dbo.Quotation's AcceptedVersionId into a Draft
-- dbo.SalesOrder and copies all dbo.QuotationLine rows into dbo.SalesOrderLine.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ConvertQuotationToSalesOrder
    @QuotationId        BIGINT,
    @SalesRepId         BIGINT,
    @ProductionFactoryId BIGINT,
    @ActorUserId        BIGINT,
    @SalesOrderId       BIGINT       OUTPUT,
    @OrderNumber        NVARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0;
    DECLARE @CustId BIGINT, @OwningFac BIGINT, @VerId BIGINT, @CurrentCode NVARCHAR(40);
    DECLARE @CurId BIGINT, @ExRate DECIMAL(18,8), @PayTermId BIGINT, @IncTax BIT;
    DECLARE @Sub DECIMAL(18,2), @Disc DECIMAL(18,2), @Tax DECIMAL(18,2), @Tot DECIMAL(18,2), @TotBase DECIMAL(18,2);

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT
            @CustId      = q.CustomerCompanyId,
            @OwningFac   = q.OwningFactoryId,
            @VerId       = q.AcceptedVersionId,
            @CurrentCode = sd.Code
        FROM dbo.Quotation AS q WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = q.StatusId AND sd.IsDeleted = 0
        WHERE q.Id = @QuotationId AND q.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51561, N'Quotation does not exist.', 1;
        IF @CurrentCode <> N'Accepted' OR @VerId IS NULL
            THROW 51562, N'Quotation must be Accepted with an AcceptedVersionId before conversion.', 1;

        SELECT
            @CurId    = qv.CurrencyId,
            @ExRate   = qv.ExchangeRate,
            @PayTermId = qv.PaymentTermId,
            @IncTax   = qv.PricesIncludeTax,
            @Sub      = qv.SubtotalAmount,
            @Disc     = qv.DiscountAmount,
            @Tax      = qv.TaxAmount,
            @Tot      = qv.TotalAmount,
            @TotBase  = qv.TotalAmountBase
        FROM dbo.QuotationVersion AS qv
        WHERE qv.Id = @VerId AND qv.IsDeleted = 0;

        EXEC dbo.usp_CreateSalesOrder
            @CustomerCompanyId   = @CustId,
            @QuotationVersionId  = @VerId,
            @SalesRepId          = @SalesRepId,
            @OwningFactoryId     = @OwningFac,
            @ProductionFactoryId = @ProductionFactoryId,
            @CurrencyId          = @CurId,
            @ExchangeRate        = @ExRate,
            @PaymentTermId       = @PayTermId,
            @PricesIncludeTax    = @IncTax,
            @ActorUserId         = @ActorUserId,
            @SalesOrderId        = @SalesOrderId OUTPUT,
            @OrderNumber         = @OrderNumber OUTPUT;

        UPDATE dbo.SalesOrder
        SET SubtotalAmount  = @Sub,
            DiscountAmount  = @Disc,
            TaxAmount       = @Tax,
            TotalAmount     = @Tot,
            TotalAmountBase = @TotBase
        WHERE Id = @SalesOrderId;

        INSERT INTO dbo.SalesOrderLine
            (SalesOrderId, ProductModelId, QuotationLineId, Quantity, UnitPrice,
             DiscountPercent, LineNetAmount, TaxCodeId, TaxRatePercent, TaxAmount,
             LineTotal, CreatedById)
        SELECT
            @SalesOrderId, ql.ProductModelId, ql.Id, ql.Quantity, ql.UnitPrice,
            ql.DiscountPercent, ql.LineNetAmount, ql.TaxCodeId, ql.TaxRatePercent, ql.TaxAmount,
            ql.LineTotal, @ActorUserId
        FROM dbo.QuotationLine AS ql
        WHERE ql.QuotationVersionId = @VerId AND ql.IsDeleted = 0;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
