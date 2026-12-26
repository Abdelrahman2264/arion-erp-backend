-- =============================================================================
-- usp_AllocateDocumentNumber
-- Module: 01_System
-- Atomically allocates the next formatted document number from dbo.NumberSequence.
-- Respects DocumentType, optional ProductLine, FiscalYear, and ResetPolicy.
-- Concurrency: uses UPDLOCK, HOLDLOCK within a transaction to prevent duplicates.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AllocateDocumentNumber
    @DocumentTypeCode   NVARCHAR(50),
    @ProductLineId      BIGINT          = NULL,
    @FiscalYear         INT             = NULL,
    @ActorUserId        BIGINT,
    @AllocatedValue     BIGINT          OUTPUT,
    @DocumentNumber     NVARCHAR(60)    OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @DocumentTypeCode IS NULL OR LEN(LTRIM(RTRIM(@DocumentTypeCode))) = 0
        THROW 51001, N'DocumentTypeCode is required.', 1;

    IF @ActorUserId IS NULL OR @ActorUserId <= 0
        THROW 51002, N'Valid ActorUserId is required.', 1;

    DECLARE @DocumentTypeId BIGINT;
    SELECT @DocumentTypeId = dt.Id
    FROM dbo.DocumentType AS dt
    WHERE dt.Code = @DocumentTypeCode
      AND dt.IsDeleted = 0
      AND dt.IsActive = 1;

    IF @DocumentTypeId IS NULL
        THROW 51003, N'DocumentType does not exist or is inactive.', 1;

    DECLARE @OwnTran BIT = 0;
    DECLARE @EffectiveYear INT = ISNULL(@FiscalYear, YEAR(SYSUTCDATETIME()));
    DECLARE @SequenceId BIGINT;
    DECLARE @Prefix NVARCHAR(20);
    DECLARE @Padding TINYINT;
    DECLARE @ResetPolicy NVARCHAR(10);
    DECLARE @CurrentNext BIGINT;
    DECLARE @TemplatePrefix NVARCHAR(20);
    DECLARE @TemplatePadding TINYINT;
    DECLARE @TemplateReset NVARCHAR(10);

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @OwnTran = 1;
        END

        -- First try exact match for requested fiscal year and product line
        SELECT TOP (1)
            @SequenceId   = ns.Id,
            @Prefix       = ns.Prefix,
            @Padding      = ns.Padding,
            @ResetPolicy  = ns.ResetPolicy,
            @CurrentNext  = ns.NextValue
        FROM dbo.NumberSequence AS ns WITH (UPDLOCK, HOLDLOCK)
        WHERE ns.DocumentTypeId = @DocumentTypeId
          AND ((@ProductLineId IS NULL AND ns.ProductLineId IS NULL) OR ns.ProductLineId = @ProductLineId)
          AND (ns.ResetPolicy = N'None' OR ns.FiscalYear = @EffectiveYear)
          AND ns.IsDeleted = 0
        ORDER BY CASE WHEN ns.FiscalYear = @EffectiveYear THEN 0 ELSE 1 END, ns.Id;

        -- If no yearly row exists yet for @EffectiveYear, clone metadata from existing template row
        IF @SequenceId IS NULL
        BEGIN
            SELECT TOP (1)
                @TemplatePrefix  = ns.Prefix,
                @TemplatePadding = ns.Padding,
                @TemplateReset   = ns.ResetPolicy
            FROM dbo.NumberSequence AS ns WITH (UPDLOCK, HOLDLOCK)
            WHERE ns.DocumentTypeId = @DocumentTypeId
              AND ((@ProductLineId IS NULL AND ns.ProductLineId IS NULL) OR ns.ProductLineId = @ProductLineId)
              AND ns.IsDeleted = 0
            ORDER BY ns.FiscalYear DESC, ns.Id DESC;

            IF @TemplatePrefix IS NULL
                THROW 51004, N'No NumberSequence configuration found for the specified DocumentType and ProductLine.', 1;

            INSERT INTO dbo.NumberSequence
                (DocumentTypeId, ProductLineId, FiscalYear, Prefix, Padding, NextValue, ResetPolicy, CreatedById)
            VALUES
                (@DocumentTypeId, @ProductLineId,
                 CASE WHEN @TemplateReset = N'Yearly' THEN @EffectiveYear ELSE NULL END,
                 @TemplatePrefix, @TemplatePadding, 2, @TemplateReset, @ActorUserId);

            SET @SequenceId     = SCOPE_IDENTITY();
            SET @Prefix         = @TemplatePrefix;
            SET @Padding        = @TemplatePadding;
            SET @ResetPolicy    = @TemplateReset;
            SET @AllocatedValue = 1;
        END
        ELSE
        BEGIN
            SET @AllocatedValue = @CurrentNext;

            UPDATE dbo.NumberSequence
            SET NextValue   = @CurrentNext + 1,
                UpdatedAt   = SYSUTCDATETIME(),
                UpdatedById = @ActorUserId
            WHERE Id = @SequenceId;
        END

        DECLARE @NumPart NVARCHAR(30) = CAST(@AllocatedValue AS NVARCHAR(30));
        IF LEN(@NumPart) < @Padding
            SET @NumPart = RIGHT(REPLICATE(N'0', @Padding) + @NumPart, @Padding);

        IF @ResetPolicy = N'Yearly'
            SET @DocumentNumber = @Prefix + N'-' + CAST(@EffectiveYear AS NVARCHAR(4)) + N'-' + @NumPart;
        ELSE
            SET @DocumentNumber = @Prefix + N'-' + @NumPart;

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
