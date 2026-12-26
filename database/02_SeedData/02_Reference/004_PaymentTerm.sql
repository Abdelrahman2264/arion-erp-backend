SET NOCOUNT ON;

-- PaymentTerm: full upfront, on delivery, or credit of N days (SAL-007).
-- The credit periods below are examples: change them to the company's terms.
INSERT INTO dbo.PaymentTerm (Code, Name, TermType, DueDays, CreatedById)
SELECT v.Code, v.Name, v.TermType, v.DueDays, 1
FROM (VALUES (N'UPFRONT',     N'Full upfront payment', N'Upfront',    CAST(NULL AS INT)),
             (N'ON_DELIVERY', N'Payment on delivery',  N'OnDelivery', CAST(NULL AS INT)),
             (N'NET_15',      N'Credit 15 days',       N'Credit',     15),
             (N'NET_30',      N'Credit 30 days',       N'Credit',     30),
             (N'NET_60',      N'Credit 60 days',       N'Credit',     60)) v (Code, Name, TermType, DueDays)
WHERE NOT EXISTS (SELECT 1 FROM dbo.PaymentTerm x WHERE x.Code = v.Code AND x.IsDeleted = 0);

-- -----------------------------------------------------------------------------
GO
