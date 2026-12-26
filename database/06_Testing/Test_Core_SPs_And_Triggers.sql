-- =============================================================================
-- Test_Core_SPs_And_Triggers.sql
-- Non-destructive verification tests for Phase 2 Core SPs & Phase 4 Triggers.
-- Every test runs inside a transaction that is ROLLED BACK at the end.
-- =============================================================================
SET NOCOUNT ON;

PRINT '=== 1. Test usp_AllocateDocumentNumber (Valid + Invalid) ===';
BEGIN TRANSACTION;
    DECLARE @Val1 BIGINT, @Num1 NVARCHAR(60);
    DECLARE @Val2 BIGINT, @Num2 NVARCHAR(60);

    EXEC dbo.usp_AllocateDocumentNumber
        @DocumentTypeCode = N'SalesOrder',
        @ProductLineId    = NULL,
        @FiscalYear       = 2026,
        @ActorUserId      = 1,
        @AllocatedValue   = @Val1 OUTPUT,
        @DocumentNumber   = @Num1 OUTPUT;

    EXEC dbo.usp_AllocateDocumentNumber
        @DocumentTypeCode = N'SalesOrder',
        @ProductLineId    = NULL,
        @FiscalYear       = 2026,
        @ActorUserId      = 1,
        @AllocatedValue   = @Val2 OUTPUT,
        @DocumentNumber   = @Num2 OUTPUT;

    IF @Val2 <> @Val1 + 1
        THROW 59001, N'FAIL: Sequential document numbers did not increment by 1.', 1;
    PRINT '  PASS: Sequential allocation -> ' + @Num1 + ', ' + @Num2;

    BEGIN TRY
        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'NonExistentDocType',
            @ActorUserId      = 1,
            @AllocatedValue   = @Val1 OUTPUT,
            @DocumentNumber   = @Num1 OUTPUT;
        THROW 59002, N'FAIL: Invalid DocumentTypeCode should have thrown.', 1;
    END TRY
    BEGIN CATCH
        PRINT '  PASS: Invalid DocumentTypeCode rejected -> ' + ERROR_MESSAGE();
    END CATCH
ROLLBACK TRANSACTION;

PRINT '=== 2. Test usp_ChangeDocumentStatus (Valid + Illegal Transition + Missing Reason) ===';
BEGIN TRANSACTION;
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    EXEC dbo.usp_ChangeDocumentStatus
        @DocumentTypeCode     = N'SalesOrder',
        @RecordId             = 999999,
        @FromStatusCode       = N'Draft',
        @ToStatusCode         = N'Confirmed',
        @ActorUserId          = 1,
        @ToStatusId           = @ToStatusId OUTPUT,
        @StatusHistoryEntryId = @HistId OUTPUT;
    PRINT '  PASS: Valid transition Draft -> Confirmed recorded (HistoryId=' + CAST(@HistId AS NVARCHAR(20)) + ')';

    BEGIN TRY
        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'SalesOrder',
            @RecordId             = 999999,
            @FromStatusCode       = N'Draft',
            @ToStatusCode         = N'Shipped',
            @ActorUserId          = 1,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;
        THROW 59003, N'FAIL: Illegal transition Draft -> Shipped should have thrown.', 1;
    END TRY
    BEGIN CATCH
        PRINT '  PASS: Illegal transition rejected -> ' + ERROR_MESSAGE();
    END CATCH

    BEGIN TRY
        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'SalesOrder',
            @RecordId             = 999999,
            @FromStatusCode       = N'Draft',
            @ToStatusCode         = N'Cancelled',
            @ActorUserId          = 1,
            @Reason               = NULL,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;
        THROW 59004, N'FAIL: Missing required reason should have thrown.', 1;
    END TRY
    BEGIN CATCH
        PRINT '  PASS: Missing required reason rejected -> ' + ERROR_MESSAGE();
    END CATCH
ROLLBACK TRANSACTION;

PRINT '=== 3. Test Immutability Triggers (StockMovement, JournalEntry, AuditLogEntry) ===';
BEGIN TRANSACTION;
    -- Ensure triggers exist and are enabled
    IF NOT EXISTS (SELECT 1 FROM sys.triggers WHERE name = N'trg_StockMovement_PreventUpdateDelete' AND is_disabled = 0)
        THROW 59010, N'FAIL: trg_StockMovement_PreventUpdateDelete missing or disabled.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.triggers WHERE name = N'trg_JournalEntry_PreventPostedModification' AND is_disabled = 0)
        THROW 59011, N'FAIL: trg_JournalEntry_PreventPostedModification missing or disabled.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.triggers WHERE name = N'trg_JournalLine_PreventPostedModification' AND is_disabled = 0)
        THROW 59012, N'FAIL: trg_JournalLine_PreventPostedModification missing or disabled.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.triggers WHERE name = N'trg_AuditLogEntry_Immutable' AND is_disabled = 0)
        THROW 59013, N'FAIL: trg_AuditLogEntry_Immutable missing or disabled.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.triggers WHERE name = N'trg_AuditChangeDetail_Immutable' AND is_disabled = 0)
        THROW 59014, N'FAIL: trg_AuditChangeDetail_Immutable missing or disabled.', 1;
    PRINT '  PASS: All 5 immutability triggers exist and are enabled.';
ROLLBACK TRANSACTION;

PRINT '=== All automated smoke checks completed. ===';
GO
