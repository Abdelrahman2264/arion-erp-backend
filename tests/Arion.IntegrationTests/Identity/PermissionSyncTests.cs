using Arion.Api.Authorization;
using Arion.Application.Common.Security;
using Arion.Infrastructure.Persistence;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace Arion.IntegrationTests.Identity;

public sealed class PermissionSyncTests
{
    private const string AdminEmail = "admin@arion.test";
    private const string AdminPassword = "DevTest!Password123";

    [Fact]
    public async Task StartupSyncsPermissionsGrantsAdminAndSecondRunIsNoOp()
    {
        var connectionString = Environment.GetEnvironmentVariable("ARION_TEST_CONNECTION");
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            return;
        }

        await using var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Development");
            builder.UseSetting("ConnectionStrings:ArionDb", connectionString);
            builder.UseSetting("Jwt:Key", "test-signing-key-that-is-at-least-40-chars-long!");
            builder.UseSetting("Seed:AdminEmail", AdminEmail);
            builder.UseSetting("Seed:AdminPassword", AdminPassword);
            builder.UseSetting("PermissionSync:Enabled", "true");
        });

        // Trigger host startup (runs DevelopmentSeeder + PermissionSyncHostedService).
        using var _ = factory.CreateClient();

        var definitions = PermissionDefinitionScanner.Scan([typeof(Program).Assembly]);

        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ArionDbContext>();
        var settings = scope.ServiceProvider.GetRequiredService<PermissionSyncSettings>();
        var syncService = scope.ServiceProvider.GetRequiredService<IPermissionSyncService>();

        var dbCodes = await db.Permissions.Select(p => p.Code).ToHashSetAsync();
        foreach (var def in definitions)
        {
            Assert.Contains(def.Code, dbCodes);
        }

        var adminRole = await db.Roles.FirstOrDefaultAsync(r => r.Code == settings.AdminRoleCode && r.IsActive);
        Assert.NotNull(adminRole);

        var activePermissionIds = await db.Permissions
            .Where(p => p.IsActive)
            .Select(p => p.Id)
            .ToListAsync();

        var adminGrantIds = await db.RolePermissions
            .Where(rp => rp.RoleId == adminRole.Id)
            .Select(rp => rp.PermissionId)
            .ToHashSetAsync();

        foreach (var permissionId in activePermissionIds)
        {
            Assert.Contains(permissionId, adminGrantIds);
        }

        var secondRun = await syncService.SyncAsync(definitions);
        Assert.Equal(0, secondRun.Inserted);
        Assert.Equal(0, secondRun.GrantedToAdmin);
    }
}
