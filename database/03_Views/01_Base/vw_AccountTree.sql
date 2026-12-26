SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_AccountTree
AS
WITH AccountCte AS (
    SELECT
        a.Id                AS AccountId,
        a.AccountCode,
        a.Name              AS AccountName,
        a.AccountType,
        a.NormalSide,
        a.ParentAccountId,
        CAST(NULL AS NVARCHAR(30))  AS ParentAccountCode,
        CAST(NULL AS NVARCHAR(200)) AS ParentAccountName,
        a.IsPostable,
        a.SystemRole,
        a.IsActive,
        0                   AS AccountLevel,
        CAST(a.AccountCode AS NVARCHAR(1000)) AS AccountPath
    FROM dbo.Account AS a
    WHERE a.ParentAccountId IS NULL
      AND a.IsDeleted = 0
      AND a.IsSimulated = 0

    UNION ALL

    SELECT
        c.Id                AS AccountId,
        c.AccountCode,
        c.Name              AS AccountName,
        c.AccountType,
        c.NormalSide,
        c.ParentAccountId,
        p.AccountCode       AS ParentAccountCode,
        p.AccountName       AS ParentAccountName,
        c.IsPostable,
        c.SystemRole,
        c.IsActive,
        p.AccountLevel + 1  AS AccountLevel,
        CAST(p.AccountPath + N' > ' + c.AccountCode AS NVARCHAR(1000)) AS AccountPath
    FROM dbo.Account AS c
    INNER JOIN AccountCte AS p
        ON p.AccountId = c.ParentAccountId
    WHERE c.IsDeleted = 0
      AND c.IsSimulated = 0
)
SELECT
    AccountId,
    AccountCode,
    AccountName,
    AccountType,
    NormalSide,
    ParentAccountId,
    ParentAccountCode,
    ParentAccountName,
    AccountLevel,
    AccountPath,
    IsPostable,
    SystemRole,
    IsActive
FROM AccountCte;
GO
