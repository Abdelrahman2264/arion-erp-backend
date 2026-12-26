-- =============================================================================
-- usp_GeneratePayslips
-- Module: 10_HR
-- Generates missing dbo.Payslip rows for every dbo.PayrollLine of a PayrollRun.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GeneratePayslips
    @PayrollRunId   BIGINT,
    @ActorUserId    BIGINT,
    @GeneratedCount INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @LineId BIGINT, @Val BIGINT, @Num NVARCHAR(60);
    SET @GeneratedCount = 0;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        DECLARE SlipCur CURSOR LOCAL FAST_FORWARD FOR
            SELECT pl.Id
            FROM dbo.PayrollLine AS pl
            WHERE pl.PayrollRunId = @PayrollRunId
              AND pl.IsDeleted = 0
              AND NOT EXISTS (
                  SELECT 1 FROM dbo.Payslip AS ps
                  WHERE ps.PayrollLineId = pl.Id AND ps.IsDeleted = 0
              );

        OPEN SlipCur;
        FETCH NEXT FROM SlipCur INTO @LineId;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC dbo.usp_AllocateDocumentNumber
                @DocumentTypeCode = N'Payslip',
                @ActorUserId      = @ActorUserId,
                @AllocatedValue   = @Val OUTPUT,
                @DocumentNumber   = @Num OUTPUT;

            INSERT INTO dbo.Payslip (PayrollLineId, PayslipNumber, GeneratedAt, CreatedById)
            VALUES (@LineId, LEFT(@Num, 30), SYSUTCDATETIME(), @ActorUserId);

            SET @GeneratedCount = @GeneratedCount + 1;
            FETCH NEXT FROM SlipCur INTO @LineId;
        END
        CLOSE SlipCur; DEALLOCATE SlipCur;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'SlipCur') >= 0 BEGIN CLOSE SlipCur; DEALLOCATE SlipCur; END
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
