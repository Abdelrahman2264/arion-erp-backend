using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Results;

namespace Arion.Application.Identity.Auth;

public sealed record ResolvedAccess(long RoleId, long? FactoryId);

public interface IAccessResolver
{
    Task<Result<ResolvedAccess>> ResolveAsync(
        long userId,
        long? requestedFactoryId,
        SessionPlatform platform,
        CancellationToken ct = default);
}
