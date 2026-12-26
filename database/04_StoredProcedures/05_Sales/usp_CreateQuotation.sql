-- =============================================================================
-- usp_CreateQuotation
-- Module: 05_Sales
-- Creates a Draft dbo.Quotation and its initial version (VersionNo = 1).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateQuotation
    @OpportunityId          BIGINT          = NULL,
    @CustomerCompanyId      BIGINT,
    @OwningFactoryId        BIGINT,
    @CurrencyId             BIGINT,
    @ExchangeRate           DECIMAL(18,8)   = 1,
    @PaymentTermId          BIGINT,
    @PricesIncludeTax       BIT             = 0,
    @ValidUntil             DATE            = NULL,
    @Notes                  NVARCHAR(1000)  = NULL,
    @ActorUserId            BIGINT,
    @QuotationId            BIGINT          OUTPUT,
    @QuotationVersionId     BIGINT          OUTPUT,
    @QuotationNumber        NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @DocTypeId BIGINT, @DraftStatusId BIGINT;
    SELECT @DocTypeId = dt.Id, @DraftStatusId = sd.Id
    FROM dbo.DocumentType AS dt
    INNER JOIN dbo.StatusDefinition AS sd
        ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Draft' AND sd.IsDeleted = 0
    WHERE dt.Code = N'Quotation' AND dt.IsDeleted = 0;

    DECLARE @OwnTran BIT = 0, @Val BIGINT, @Num NVARCHAR(60);

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'Quotation',
            @ActorUserId      = @ActorUserId,
            @AllocatedValue   = @Val OUTPUT,
            @DocumentNumber   = @Num OUTPUT;

        SET @QuotationNumber = LEFT(@Num, 30);

        INSERT INTO dbo.Quotation
            (QuotationNumber, OpportunityId, CustomerCompanyId, OwningFactoryId,
             StatusDocumentTypeId, StatusId, CurrentVersionNo, IsSimulated, CreatedById)
        VALUES
            (@QuotationNumber, @OpportunityId, @CustomerCompanyId, @OwningFactoryId,
             @DocTypeId, @DraftStatusId, 1, 0, @ActorUserId);

        SET @QuotationId = SCOPE_IDENTITY();

        INSERT INTO dbo.QuotationVersion
            (QuotationId, VersionNo, QuotationDate, ValidUntil, CurrencyId, ExchangeRate,
             PaymentTermId, PricesIncludeTax, SubtotalAmount, DiscountAmount, TaxAmount,
             TotalAmount, TotalAmountBase, Notes, CreatedById)
        VALUES
            (@QuotationId, 1, CAST(SYSUTCDATETIME() AS DATE), @ValidUntil, @CurrencyId, @ExchangeRate,
             @PaymentTermId, @PricesIncludeTax, 0, 0, 0, 0, 0, @Notes, @ActorUserId);

        SET @QuotationVersionId = SCOPE_IDENTITY();

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
