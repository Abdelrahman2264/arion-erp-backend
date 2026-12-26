using Arion.Application.Common.Security;
using Arion.Application.Identity.Auth;
using Arion.Domain.Identity.Enums;
using Arion.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Primitives;

namespace Arion.Infrastructure.Identity;

internal sealed class PermissionService(
    ArionDbContext db,
    IAccessResolver accessResolver,
    IMemoryCache cache,
    PermissionCacheState state) : IPermissionService
{
    private static readonly TimeSpan CacheDuration = TimeSpan.FromMinutes(5);

    public async Task<IReadOnlySet<string>> GetPermissionCodesAsync(
        long userId,
        long? factoryId,
        string platform,
        CancellationToken ct)
    {
        if (!Enum.TryParse<SessionPlatform>(platform, ignoreCase: true, out var sessionPlatform))
        {
            return new HashSet<string>(StringComparer.Ordinal);
        }

        var cacheKey = $"perm:{userId}:{factoryId}:{sessionPlatform}";
        if (cache.TryGetValue(cacheKey, out IReadOnlySet<string>? cached) && cached is not null)
        {
            return cached;
        }

        var accessResult = await accessResolver.ResolveAsync(userId, factoryId, sessionPlatform, ct);
        if (accessResult.IsFailure)
        {
            return new HashSet<string>(StringComparer.Ordinal);
        }

        var rootRoleId = accessResult.Value.RoleId;

        var inclusions = await db.RoleInclusions
            .AsNoTracking()
            .Select(ri => new { ri.RoleId, ri.IncludedRoleId })
            .ToListAsync(ct);

        var childrenByRole = inclusions
            .GroupBy(x => x.RoleId)
            .ToDictionary(g => g.Key, g => g.Select(x => x.IncludedRoleId).ToList());

        var roleIds = ExpandRoles(rootRoleId, childrenByRole);

        var codes = await (
                from rp in db.RolePermissions.AsNoTracking()
                join p in db.Permissions.AsNoTracking() on rp.PermissionId equals p.Id
                where roleIds.Contains(rp.RoleId) && p.IsActive
                select p.Code)
            .ToListAsync(ct);

        var result = new HashSet<string>(codes, StringComparer.Ordinal);

        var options = new MemoryCacheEntryOptions()
            .SetAbsoluteExpiration(CacheDuration)
            .AddExpirationToken(new CancellationChangeToken(state.GetResetToken()));

        cache.Set(cacheKey, result, options);
        state.TrackKey(userId, cacheKey);

        return result;
    }

    public void InvalidateUser(long userId)
    {
        foreach (var key in state.TakeKeysForUser(userId))
        {
            cache.Remove(key);
        }
    }

    public void InvalidateAll() => state.ResetAll();

    private static HashSet<long> ExpandRoles(long rootRoleId, Dictionary<long, List<long>> childrenByRole)
    {
        var visited = new HashSet<long>();
        var stack = new Stack<long>();
        stack.Push(rootRoleId);

        while (stack.Count > 0)
        {
            var current = stack.Pop();
            if (!visited.Add(current))
            {
                continue;
            }

            if (childrenByRole.TryGetValue(current, out var included))
            {
                foreach (var childId in included)
                {
                    if (!visited.Contains(childId))
                    {
                        stack.Push(childId);
                    }
                }
            }
        }

        return visited;
    }
}
