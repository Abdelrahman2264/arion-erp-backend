-- =============================================================================
-- usp_CalculatePayroll
-- Module: 10_HR
-- Calculates dbo.PayrollLine rows for a Draft dbo.PayrollRun from active
-- Approved SalaryStructure records and rolls up run header totals.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CalculatePayroll
    @PayrollRunId   BIGINT,
    @ActorUserId    BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OwnTran BIT = 0, @Month DATE, @CurrentCode NVARCHAR(40);
    DECLARE @ToStatusId BIGINT, @HistId BIGINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        SELECT @Month = pr.PayrollMonth, @CurrentCode = sd.Code
        FROM dbo.PayrollRun AS pr WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.StatusDefinition AS sd ON sd.Id = pr.StatusId AND sd.IsDeleted = 0
        WHERE pr.Id = @PayrollRunId AND pr.IsDeleted = 0;

        IF @CurrentCode IS NULL THROW 51821, N'PayrollRun does not exist.', 1;
        IF @CurrentCode <> N'Draft' THROW 51822, N'Only Draft PayrollRuns can be calculated.', 1;

        DELETE FROM dbo.PayrollLine WHERE PayrollRunId = @PayrollRunId;

        INSERT INTO dbo.PayrollLine
            (PayrollRunId, EmployeeId, WorkedDays, BasicSalaryBase, AllowancesBase,
             BonusesBase, OvertimeMinutes, OvertimePayBase, UnpaidLeaveDays,
             UnpaidLeaveDeductionBase, AdvanceLoanDeductionBase, GrossPayBase,
             IncomeTaxBase, EmployeeInsuranceBase, EmployerInsuranceBase,
             OtherDeductionsBase, TotalDeductionsBase, NetPayBase, CreatedById)
        SELECT
            @PayrollRunId,
            ss.EmployeeId,
            0,
            ss.BasicSalary,
            0, 0, 0, 0, 0, 0, 0,
            ss.BasicSalary,
            0, 0, 0, 0, 0,
            ss.BasicSalary,
            @ActorUserId
        FROM dbo.SalaryStructure AS ss
        INNER JOIN dbo.StatusDefinition AS st
            ON st.Id = ss.StatusId AND st.Code = N'Approved' AND st.IsDeleted = 0
        WHERE ss.IsDeleted = 0
          AND ss.IsSimulated = 0
          AND ss.EffectiveFrom <= EOMONTH(@Month)
          AND (ss.EffectiveTo IS NULL OR ss.EffectiveTo >= @Month);

        EXEC dbo.usp_ChangeDocumentStatus
            @DocumentTypeCode     = N'PayrollRun',
            @RecordId             = @PayrollRunId,
            @FromStatusCode       = N'Draft',
            @ToStatusCode         = N'Prepared',
            @ActorUserId          = @ActorUserId,
            @ToStatusId           = @ToStatusId OUTPUT,
            @StatusHistoryEntryId = @HistId OUTPUT;

        UPDATE pr
        SET EmployeeCount              = ISNULL(agg.Cnt, 0),
            TotalGrossBase             = ISNULL(agg.Gross, 0),
            TotalDeductionsBase        = ISNULL(agg.Ded, 0),
            TotalIncomeTaxBase         = ISNULL(agg.Tax, 0),
            TotalEmployeeInsuranceBase = ISNULL(agg.EmpIns, 0),
            TotalEmployerInsuranceBase = ISNULL(agg.EmprIns, 0),
            TotalNetBase               = ISNULL(agg.Net, 0),
            StatusId                   = @ToStatusId,
            UpdatedAt                  = SYSUTCDATETIME(),
            UpdatedById                = @ActorUserId
        FROM dbo.PayrollRun AS pr
        OUTER APPLY (
            SELECT
                COUNT(*)                   AS Cnt,
                SUM(GrossPayBase)          AS Gross,
                SUM(TotalDeductionsBase)   AS Ded,
                SUM(IncomeTaxBase)         AS Tax,
                SUM(EmployeeInsuranceBase) AS EmpIns,
                SUM(EmployerInsuranceBase) AS EmprIns,
                SUM(NetPayBase)            AS Net
            FROM dbo.PayrollLine AS pl
            WHERE pl.PayrollRunId = @PayrollRunId AND pl.IsDeleted = 0
        ) AS agg
        WHERE pr.Id = @PayrollRunId;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
