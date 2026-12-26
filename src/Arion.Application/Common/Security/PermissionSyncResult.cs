namespace Arion.Application.Common.Security;

public sealed record PermissionSyncResult(
    int Inserted,
    int DescriptionsUpdated,
    int GrantedToAdmin,
    IReadOnlyList<string> Warnings);
