using Arion.Application.Identity.Auth;
using Arion.Domain.Identity.Enums;
using Arion.Infrastructure.Persistence;
using Arion.SharedKernel.Results;
using Microsoft.EntityFrameworkCore;

namespace Arion.Infrastructure.Identity;

public sealed class AccessResolver(ArionDbContext db) : IAccessResolver
{
    public async Task<Result<ResolvedAccess>> ResolveAsync(
        long userId,
        long? requestedFactoryId,
        SessionPlatform platform,
        CancellationToken ct = default)
    {
        var scope = await db.UserScopes
            .AsNoTracking()
            .FirstOrDefaultAsync(s => s.UserAccountId == userId, ct);

        var accesses = await db.UserFactoryAccesses
            .AsNoTracking()
            .Where(a => a.UserAccountId == userId)
            .ToListAsync(ct);

        var scopeMode = scope?.ScopeMode ?? ScopeMode.OwnFactory;
        long roleId;
        long? factoryId;

        if (scopeMode == ScopeMode.AllFactories)
        {
            if (scope?.GlobalRoleId is null)
            {
                return Result<ResolvedAccess>.Failure(
                    ResultError.Forbidden("identity.no_access", "User has no assigned role."));
            }

            roleId = scope.GlobalRoleId.Value;

            // TODO: when MasterData.Factory exists, allow any active factory
            if (requestedFactoryId.HasValue)
            {
                var matching = accesses.FirstOrDefault(a => a.FactoryId == requestedFactoryId.Value);
                factoryId = matching?.FactoryId;
            }
            else
            {
                factoryId = accesses.FirstOrDefault(a => a.IsDefault)?.FactoryId;
            }
        }
        else
        {
            if (accesses.Count == 0)
            {
                return Result<ResolvedAccess>.Failure(
                    ResultError.Forbidden("identity.no_access", "User has no factory access."));
            }

            var selected = requestedFactoryId.HasValue
                ? accesses.FirstOrDefault(a => a.FactoryId == requestedFactoryId.Value)
                : accesses.FirstOrDefault(a => a.IsDefault)
                    ?? (accesses.Count == 1 ? accesses[0] : null);

            if (selected is null)
            {
                return Result<ResolvedAccess>.Failure(
                    ResultError.Forbidden("identity.factory_not_allowed", "User does not have access to the requested factory."));
            }

            roleId = selected.RoleId;
            factoryId = selected.FactoryId;
        }

        var role = await db.Roles
            .AsNoTracking()
            .FirstOrDefaultAsync(r => r.Id == roleId, ct);

        if (role is null || !role.IsActive || !role.AllowsPlatform(platform))
        {
            return Result<ResolvedAccess>.Failure(
                ResultError.Forbidden("identity.platform_not_allowed", "User role is not allowed on this platform."));
        }

        return Result<ResolvedAccess>.Success(new ResolvedAccess(role.Id, factoryId));
    }
}
