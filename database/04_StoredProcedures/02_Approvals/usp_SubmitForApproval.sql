-- =============================================================================
-- usp_SubmitForApproval
-- Module: 02_Approvals
-- Creates a new dbo.ApprovalRequest in Pending status and generates all
-- dbo.ApprovalStep rows from active dbo.ApprovalTier configuration.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_SubmitForApproval
    @ApprovalTypeCode   NVARCHAR(60),
    @DocumentTypeCode   NVARCHAR(50),
    @SubjectRecordId    BIGINT,
    @RequesterId        BIGINT,
    @FactoryId          BIGINT          = NULL,
    @Amount             DECIMAL(18,2)   = NULL,
    @CurrencyId         BIGINT          = NULL,
    @AmountBase         DECIMAL(18,2)   = NULL,
    @Reason             NVARCHAR(1000)  = NULL,
    @IsSimulated        BIT             = 0,
    @ApprovalRequestId  BIGINT          OUTPUT,
    @RequestNumber      NVARCHAR(30)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @SubjectRecordId IS NULL OR @SubjectRecordId <= 0
        THROW 51201, N'Valid SubjectRecordId is required.', 1;

    IF @RequesterId IS NULL OR @RequesterId <= 0
        THROW 51202, N'Valid RequesterId is required.', 1;

    DECLARE @ApprovalTypeId BIGINT;
    DECLARE @RequiresReason BIT;
    SELECT
        @ApprovalTypeId = atp.Id,
        @RequiresReason = atp.RequiresReason
    FROM dbo.ApprovalType AS atp
    WHERE atp.Code = @ApprovalTypeCode
      AND atp.IsDeleted = 0
      AND atp.IsActive = 1;

    IF @ApprovalTypeId IS NULL
        THROW 51203, N'ApprovalType does not exist or is inactive.', 1;

    IF @RequiresReason = 1 AND (@Reason IS NULL OR LEN(LTRIM(RTRIM(@Reason))) = 0)
        THROW 51204, N'A reason is required for this ApprovalType.', 1;

    DECLARE @DocumentTypeId BIGINT;
    SELECT @DocumentTypeId = dt.Id
    FROM dbo.DocumentType AS dt
    WHERE dt.Code = @DocumentTypeCode
      AND dt.IsDeleted = 0;

    IF @DocumentTypeId IS NULL
        THROW 51205, N'DocumentType does not exist.', 1;

    DECLARE @ApprovalDocTypeId BIGINT;
    DECLARE @PendingStatusId BIGINT;
    SELECT
        @ApprovalDocTypeId = dt.Id,
        @PendingStatusId   = sd.Id
    FROM dbo.DocumentType AS dt
    INNER JOIN dbo.StatusDefinition AS sd
        ON sd.DocumentTypeId = dt.Id
       AND sd.Code = N'Pending'
       AND sd.IsDeleted = 0
    WHERE dt.Code = N'ApprovalRequest'
      AND dt.IsDeleted = 0;

    IF @PendingStatusId IS NULL
        THROW 51206, N'ApprovalRequest Pending status is not seeded.', 1;

    DECLARE @FirstStepNo INT;
    SELECT @FirstStepNo = MIN(t.StepNo)
    FROM dbo.ApprovalTier AS t
    WHERE t.ApprovalTypeId = @ApprovalTypeId
      AND t.IsDeleted = 0
      AND t.IsActive = 1;

    IF @FirstStepNo IS NULL
        THROW 51207, N'No active ApprovalTier rows exist for this ApprovalType.', 1;

    DECLARE @OwnTran BIT = 0;
    DECLARE @AllocatedVal BIGINT;
    DECLARE @AllocatedNum NVARCHAR(60);

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        EXEC dbo.usp_AllocateDocumentNumber
            @DocumentTypeCode = N'ApprovalRequest',
            @ProductLineId    = NULL,
            @FiscalYear       = NULL,
            @ActorUserId      = @RequesterId,
            @AllocatedValue   = @AllocatedVal OUTPUT,
            @DocumentNumber   = @AllocatedNum OUTPUT;

        SET @RequestNumber = LEFT(@AllocatedNum, 30);

        INSERT INTO dbo.ApprovalRequest
            (RequestNumber, ApprovalTypeId, DocumentTypeId, SubjectRecordId,
             RequesterId, FactoryId, Amount, CurrencyId, AmountBase, Reason,
             StatusDocumentTypeId, StatusId, CurrentStepNo, RequestedAt,
             IsSimulated, CreatedById)
        VALUES
            (@RequestNumber, @ApprovalTypeId, @DocumentTypeId, @SubjectRecordId,
             @RequesterId, @FactoryId, @Amount, @CurrencyId, @AmountBase, @Reason,
             @ApprovalDocTypeId, @PendingStatusId, @FirstStepNo, SYSUTCDATETIME(),
             @IsSimulated, @RequesterId);

        SET @ApprovalRequestId = SCOPE_IDENTITY();

        INSERT INTO dbo.ApprovalStep
            (ApprovalRequestId, ApprovalTierId, StepNo, Decision, CreatedById)
        SELECT
            @ApprovalRequestId, t.Id, t.StepNo, N'Pending', @RequesterId
        FROM dbo.ApprovalTier AS t
        WHERE t.ApprovalTypeId = @ApprovalTypeId
          AND t.IsDeleted = 0
          AND t.IsActive = 1
        ORDER BY t.StepNo;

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
