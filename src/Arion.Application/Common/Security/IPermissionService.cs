namespace Arion.Application.Common.Security;

public interface IPermissionService
{
    Task<IReadOnlySet<string>> GetPermissionCodesAsync(long userId, long? factoryId, string platform, CancellationToken ct);
    void InvalidateUser(long userId);
    void InvalidateAll();
}
