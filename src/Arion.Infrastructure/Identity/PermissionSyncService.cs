using Arion.Application.Common.Security;
using Arion.Domain.Identity.Entities;
using Arion.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Arion.Infrastructure.Identity;

public sealed partial class PermissionSyncService(
    ArionDbContext db,
    IPermissionService permissionService,
    PermissionSyncSettings settings,
    ILogger<PermissionSyncService> logger) : IPermissionSyncService
{
    private const string AppLockSql = """
        DECLARE @r INT;
        EXEC @r = sp_getapplock
            @Resource = N'Arion.PermissionSync',
            @LockMode = N'Exclusive',
            @LockOwner = N'Transaction',
            @LockTimeout = 30000;
        IF @r < 0 THROW 51000, N'Could not acquire the permission sync lock.', 1;
        """;

    public async Task<PermissionSyncResult> SyncAsync(
        IReadOnlyCollection<PermissionDefinition> definitions,
        CancellationToken ct = default)
    {
        var warnings = new List<string>();
        var inserted = 0;
        var descriptionsUpdated = 0;
        var grantedToAdmin = 0;

        await using var transaction = await db.Database.BeginTransactionAsync(ct);
        try
        {
            await db.Database.ExecuteSqlRawAsync(AppLockSql, ct);

            var modulesByCode = await db.AppModules
                .AsNoTracking()
                .ToDictionaryAsync(m => m.Code, StringComparer.OrdinalIgnoreCase, ct);

            var unknownModules = definitions
                .Where(d => !modulesByCode.ContainsKey(d.ModuleCode))
                .Select(d => $"{d.Code} (module '{d.ModuleCode}')")
                .ToList();

            if (unknownModules.Count > 0)
            {
                throw new InvalidOperationException(
                    $"Permission sync failed: unknown AppModule(s): {string.Join(", ", unknownModules)}.");
            }

            var existingPermissions = await db.Permissions.ToListAsync(ct);
            var existingByCode = existingPermissions.ToDictionary(p => p.Code, StringComparer.Ordinal);
            var existingByArea = existingPermissions.ToDictionary(
                p => (p.AppModuleId, Area: p.FunctionArea ?? string.Empty, p.Action),
                p => p);

            var declaredCodes = new HashSet<string>(StringComparer.Ordinal);

            foreach (var def in definitions)
            {
                declaredCodes.Add(def.Code);
                var module = modulesByCode[def.ModuleCode];
                var normalizedArea = string.IsNullOrWhiteSpace(def.Area) ? null : def.Area;
                var areaKey = (module.Id, Area: normalizedArea ?? string.Empty, def.Action);
                var descriptionText = def.DescriptionText;

                if (!existingByCode.TryGetValue(def.Code, out var existing))
                {
                    if (existingByArea.TryGetValue(areaKey, out var conflict))
                    {
                        throw new InvalidOperationException(
                            $"Permission sync failed: '{def.Code}' conflicts with existing permission '{conflict.Code}' on ({def.ModuleCode}, {normalizedArea ?? "<null>"}, {def.Action}).");
                    }

                    var created = Permission.Create(
                        def.Code,
                        module.Id,
                        normalizedArea,
                        def.Action,
                        def.IsBusinessRecordPermission,
                        descriptionText);

                    db.Permissions.Add(created);
                    existingByCode[def.Code] = created;
                    existingByArea[areaKey] = created;
                    inserted++;
                }
                else
                {
                    if (existing.AppModuleId != module.Id
                        || !string.Equals(existing.FunctionArea, normalizedArea, StringComparison.Ordinal)
                        || existing.Action != def.Action)
                    {
                        warnings.Add(
                            $"Permission '{def.Code}' exists with different Module/Area/Action in the database; leaving structural columns unchanged.");
                        continue;
                    }

                    if (!string.Equals(existing.Description, descriptionText, StringComparison.Ordinal))
                    {
                        existing.UpdateDescription(descriptionText);
                        descriptionsUpdated++;
                    }
                }
            }

            if (inserted > 0)
            {
                await db.SaveChangesAsync(ct);
            }

            var adminRole = await db.Roles
                .AsNoTracking()
                .FirstOrDefaultAsync(r => r.Code == settings.AdminRoleCode && r.IsActive, ct);

            if (adminRole is null)
            {
                warnings.Add($"Admin role '{settings.AdminRoleCode}' not found: no permissions granted.");
            }
            else
            {
                var activePermissions = await db.Permissions
                    .AsNoTracking()
                    .Where(p => p.IsActive)
                    .Select(p => p.Id)
                    .ToListAsync(ct);

                var existingGrantIds = await db.RolePermissions
                    .AsNoTracking()
                    .Where(rp => rp.RoleId == adminRole.Id)
                    .Select(rp => rp.PermissionId)
                    .ToHashSetAsync(ct);

                foreach (var permissionId in activePermissions)
                {
                    if (existingGrantIds.Add(permissionId))
                    {
                        db.RolePermissions.Add(RolePermission.Create(adminRole.Id, permissionId));
                        grantedToAdmin++;
                    }
                }
            }

            foreach (var existing in existingPermissions)
            {
                if (!declaredCodes.Contains(existing.Code))
                {
                    warnings.Add($"Permission '{existing.Code}' exists in the database but no endpoint declares it.");
                }
            }

            await db.SaveChangesAsync(ct);
            await transaction.CommitAsync(ct);

            if (inserted > 0 || descriptionsUpdated > 0 || grantedToAdmin > 0)
            {
                permissionService.InvalidateAll();
            }

            LogSyncCompleted(logger, inserted, descriptionsUpdated, grantedToAdmin, warnings.Count);
            return new PermissionSyncResult(inserted, descriptionsUpdated, grantedToAdmin, warnings);
        }
        catch
        {
            await transaction.RollbackAsync(ct);
            throw;
        }
    }

    [LoggerMessage(
        Level = LogLevel.Information,
        Message = "Permission sync completed: {Inserted} inserted, {Updated} descriptions updated, {Granted} granted to admin, {WarningCount} warning(s).")]
    private static partial void LogSyncCompleted(
        ILogger logger,
        int inserted,
        int updated,
        int granted,
        int warningCount);
}
