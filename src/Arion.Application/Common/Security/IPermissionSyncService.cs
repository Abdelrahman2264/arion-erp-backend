namespace Arion.Application.Common.Security;

public interface IPermissionSyncService
{
    Task<PermissionSyncResult> SyncAsync(IReadOnlyCollection<PermissionDefinition> definitions, CancellationToken ct = default);
}
