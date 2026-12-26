using Arion.Application.Common.Interfaces;
using Arion.Domain.Identity.Entities;
using Arion.Domain.Identity.Enums;
using Microsoft.EntityFrameworkCore;

namespace Arion.Infrastructure.Persistence;

public static class DevelopmentSeeder
{
    public const string SuperAdminRoleCode = "SUPER_ADMIN";

    public static async Task SeedAsync(
        ArionDbContext db,
        IPasswordHasher hasher,
        string adminEmail,
        string adminPassword,
        DateTime utcNow,
        CancellationToken ct = default)
    {
        var normalizedEmail = adminEmail.Trim();
        var exists = await db.UserAccounts
            .IgnoreQueryFilters()
            .AnyAsync(u => u.Email == normalizedEmail, ct);

        if (exists)
        {
            return;
        }

        var role = await db.Roles.FirstOrDefaultAsync(r => r.Code == SuperAdminRoleCode, ct);
        if (role is null)
        {
            role = Role.Create(
                code: SuperAdminRoleCode,
                name: "Super Administrator",
                platform: RolePlatform.All,
                isManagerRole: true,
                sortOrder: 1,
                description: "Full access. Receives every permission automatically.",
                isSystemDefault: true);
            db.Roles.Add(role);
            await db.SaveChangesAsync(ct);
        }

        var adminUser = UserAccount.CreateSystem(normalizedEmail, "Development Admin");
        adminUser.MarkPasswordChanged();
        db.UserAccounts.Add(adminUser);
        await db.SaveChangesAsync(ct);

        var credential = Credential.Create(
            adminUser.Id,
            hasher.Hash(adminPassword),
            IPasswordHasher.HashAlgorithmName,
            utcNow,
            expiresAt: null);
        db.Credentials.Add(credential);

        db.UserScopes.Add(UserScope.CreateAllFactories(adminUser.Id, role.Id));
        await db.SaveChangesAsync(ct);
    }
}
