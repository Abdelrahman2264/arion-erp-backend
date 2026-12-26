SET NOCOUNT ON;
GO

INSERT INTO dbo.Role (Code, Name, Description, Platform, IsSystemDefault, IsManagerRole, SortOrder, CreatedById)
SELECT N'SUPER_ADMIN',
       N'Super Administrator',
       N'Full access. Receives every permission automatically.',
       N'All',
       1,
       1,
       1,
       1
WHERE NOT EXISTS (SELECT 1 FROM dbo.Role r WHERE r.Code = N'SUPER_ADMIN' AND r.IsDeleted = 0);
GO
