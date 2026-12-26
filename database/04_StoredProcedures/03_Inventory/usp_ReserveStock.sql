-- =============================================================================
-- usp_ReserveStock
-- Module: 03_Inventory
-- Atomically reserves available stock (OnHand - Active Reservations >= Qty).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ReserveStock
    @ItemId                 BIGINT,
    @WarehouseId            BIGINT,
    @StockBatchId           BIGINT          = NULL,
    @MaterialRequirementId  BIGINT          = NULL,
    @Quantity               DECIMAL(18,3),
    @ActorUserId            BIGINT,
    @ReservationId          BIGINT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Quantity IS NULL OR @Quantity <= 0
        THROW 51321, N'Reservation Quantity must be greater than zero.', 1;

    DECLARE @DocTypeId BIGINT, @ActiveStatusId BIGINT;
    SELECT @DocTypeId = dt.Id, @ActiveStatusId = sd.Id
    FROM dbo.DocumentType AS dt
    INNER JOIN dbo.StatusDefinition AS sd
        ON sd.DocumentTypeId = dt.Id AND sd.Code = N'Active' AND sd.IsDeleted = 0
    WHERE dt.Code = N'Reservation' AND dt.IsDeleted = 0;

    IF @ActiveStatusId IS NULL
        THROW 51322, N'Reservation Active status is not seeded.', 1;

    DECLARE @OwnTran BIT = 0;
    DECLARE @OnHand DECIMAL(18,3) = 0;
    DECLARE @Reserved DECIMAL(18,3) = 0;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        SELECT @OnHand = ISNULL(SUM(sb.Quantity), 0)
        FROM dbo.StockBalance AS sb WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StockStatus AS ss
            ON ss.Id = sb.StockStatusId
           AND ss.IsDeleted = 0
           AND ss.IsAvailableForPlanning = 1
        WHERE sb.ItemId = @ItemId
          AND sb.WarehouseId = @WarehouseId
          AND (@StockBatchId IS NULL OR sb.StockBatchId = @StockBatchId);

        SELECT @Reserved = ISNULL(SUM(r.Quantity), 0)
        FROM dbo.Reservation AS r WITH (UPDLOCK, HOLDLOCK)
        WHERE r.ItemId = @ItemId
          AND r.WarehouseId = @WarehouseId
          AND (@StockBatchId IS NULL OR r.StockBatchId = @StockBatchId)
          AND r.StatusId = @ActiveStatusId
          AND r.IsDeleted = 0;

        IF (@OnHand - @Reserved) < @Quantity
            THROW 51323, N'Insufficient available stock to satisfy reservation.', 1;

        INSERT INTO dbo.Reservation
            (MaterialRequirementId, ItemId, StockBatchId, WarehouseId, Quantity,
             StatusDocumentTypeId, StatusId, CreatedById)
        VALUES
            (@MaterialRequirementId, @ItemId, @StockBatchId, @WarehouseId, @Quantity,
             @DocTypeId, @ActiveStatusId, @ActorUserId);

        SET @ReservationId = SCOPE_IDENTITY();

        IF @OwnTran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
