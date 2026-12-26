namespace Arion.Application.Common.Security;

public sealed class PermissionSyncSettings
{
    public const string SectionName = "PermissionSync";

    public bool Enabled { get; set; } = true;
    public string AdminRoleCode { get; set; } = "SUPER_ADMIN";
    public bool FailOnError { get; set; } = true;
}
