using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class RolePermission : AuditedEntity
{
    public long RoleId { get; private set; }
    public long PermissionId { get; private set; }

    private RolePermission() { }

    public static RolePermission Create(long roleId, long permissionId)
    {
        return new RolePermission
        {
            RoleId = roleId,
            PermissionId = permissionId
        };
    }
}
