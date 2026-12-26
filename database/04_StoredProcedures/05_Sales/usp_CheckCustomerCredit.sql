-- =============================================================================
-- usp_CheckCustomerCredit
-- Module: 05_Sales
-- Evaluates whether a customer's CreditLimit covers current outstanding
-- receivables plus a proposed order amount (in base currency).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CheckCustomerCredit
    @CustomerCompanyId      BIGINT,
    @AdditionalAmountBase   DECIMAL(18,2) = 0,
    @IsWithinCreditLimit    BIT           OUTPUT,
    @AvailableCreditBase    DECIMAL(18,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CreditLimit DECIMAL(18,2), @Outstanding DECIMAL(18,2) = 0;

    SELECT @CreditLimit = c.CreditLimit
    FROM dbo.CustomerCompany AS c
    WHERE c.Id = @CustomerCompanyId AND c.IsDeleted = 0;

    IF @CreditLimit IS NULL
        THROW 51511, N'CustomerCompany does not exist.', 1;

    SELECT @Outstanding = ISNULL(SUM(si.OutstandingAmount * si.ExchangeRate), 0)
    FROM dbo.SalesInvoice AS si
    WHERE si.CustomerCompanyId = @CustomerCompanyId
      AND si.IsDeleted = 0
      AND si.IsSimulated = 0
      AND si.OutstandingAmount > 0;

    SET @AvailableCreditBase = @CreditLimit - @Outstanding;
    SET @IsWithinCreditLimit = CASE
        WHEN (@CreditLimit = 0) OR (@AvailableCreditBase >= @AdditionalAmountBase) THEN 1
        ELSE 0
    END;
END;
GO
