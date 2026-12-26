using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.Identity.Entities;

public sealed class RoleInclusion : AuditedEntity
{
    public long RoleId { get; private set; }
    public long IncludedRoleId { get; private set; }

    private RoleInclusion() { }

    public static RoleInclusion Create(long roleId, long includedRoleId)
    {
        if (roleId == includedRoleId)
        {
            throw new InvariantViolationException("A role cannot include itself.");
        }

        return new RoleInclusion
        {
            RoleId = roleId,
            IncludedRoleId = includedRoleId
        };
    }
}
