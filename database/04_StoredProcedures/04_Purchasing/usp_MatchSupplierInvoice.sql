-- =============================================================================
-- usp_MatchSupplierInvoice
-- Module: 04_Purchasing
-- Performs 3-way match (PO line vs GR line vs SupplierInvoice line),
-- inserts dbo.ThreeWayMatchResult rows, and transitions SupplierInvoice
-- to Matched or OnHold.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_MatchSupplierInvoice
    @SupplierInvoiceId  BIGINT,
    @ActorUserId        BIGINT,
    @QuantityTolerance  DECIMAL(18,3) = 0,
    @PriceTolerance     DECIMAL(18,4) = 0,
    @MatchStatus        NVARCHAR(20)  OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @FacId BIGINT, @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT, @Now DATETIME2(3) = SYSUTCDATETIME();

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @FacId = si.FactoryId, @CurrentCode = sd.Code
        FROM dbo.SupplierInvoice AS si WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = si.StatusId AND sd.IsDeleted = 0
        WHERE si.Id = @SupplierInvoiceId AND si.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51441, N'SupplierInvoice does not exist.', 1;
        IF @CurrentCode NOT IN (N'Entered', N'OnHold')
            THROW 51442, N'SupplierInvoice must be Entered or OnHold to run 3-way match.', 1;

        INSERT INTO dbo.ThreeWayMatchResult
            (SupplierInvoiceId, SupplierInvoiceLineId, PurchaseOrderLineId, GoodsReceiptLineId,
             OrderedQuantity, ReceivedQuantity, InvoicedQuantity,
             OrderedUnitPrice, InvoicedUnitPrice, QuantityVariance, PriceVariance,
             Result, MatchedAt, CreatedById)
        SELECT
            sil.SupplierInvoiceId,
            sil.Id,
            pol.Id,
            grl.Id,
            pol.Quantity,
            ISNULL(grl.AcceptedQuantity, pol.ReceivedQuantity),
            sil.Quantity,
            pol.UnitPrice,
            sil.UnitPrice,
            sil.Quantity - ISNULL(grl.AcceptedQuantity, pol.ReceivedQuantity),
            sil.UnitPrice - pol.UnitPrice,
            CASE
                WHEN ABS(sil.Quantity - ISNULL(grl.AcceptedQuantity, pol.ReceivedQuantity)) <= @QuantityTolerance
                 AND ABS(sil.UnitPrice - pol.UnitPrice) <= @PriceTolerance
                THEN N'Matched'
                ELSE N'Mismatch'
            END,
            @Now,
            @ActorUserId
        FROM dbo.SupplierInvoiceLine AS sil
        INNER JOIN dbo.PurchaseOrderLine AS pol ON pol.Id = sil.PurchaseOrderLineId AND pol.IsDeleted = 0
        LEFT JOIN dbo.GoodsReceiptLine AS grl ON grl.Id = sil.GoodsReceiptLineId AND grl.IsDeleted = 0
        WHERE sil.SupplierInvoiceId = @SupplierInvoiceId
          AND sil.IsDeleted = 0;

        SET @MatchStatus = CASE
            WHEN EXISTS (
                SELECT 1 FROM dbo.ThreeWayMatchResult
                WHERE SupplierInvoiceId = @SupplierInvoiceId AND Result = N'Mismatch' AND MatchedAt = @Now
            ) THEN N'OnHold'
            ELSE N'Matched'
        END;

        IF @MatchStatus <> @CurrentCode
        BEGIN
            EXEC dbo.usp_ChangeDocumentStatus
                @DocumentTypeCode     = N'SupplierInvoice',
                @RecordId             = @SupplierInvoiceId,
                @FromStatusCode       = @CurrentCode,
                @ToStatusCode         = @MatchStatus,
                @ActorUserId          = @ActorUserId,
                @FactoryId            = @FacId,
                @Reason               = CASE WHEN @MatchStatus = N'OnHold' THEN N'3-way match variance detected' ELSE NULL END,
                @ToStatusId           = @ToStatusId OUTPUT,
                @StatusHistoryEntryId = @HistId OUTPUT;
        END
        ELSE
        BEGIN
            SELECT @ToStatusId = StatusId FROM dbo.SupplierInvoice WHERE Id = @SupplierInvoiceId;
        END

        UPDATE dbo.SupplierInvoice
        SET StatusId    = @ToStatusId,
            MatchedById = @ActorUserId,
            MatchedAt   = @Now,
            UpdatedAt   = @Now,
            UpdatedById = @ActorUserId
        WHERE Id = @SupplierInvoiceId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
