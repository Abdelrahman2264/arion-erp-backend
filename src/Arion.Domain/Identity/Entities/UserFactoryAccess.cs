using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class UserFactoryAccess : AuditedEntity
{
    public long UserAccountId { get; private set; }
    public long FactoryId { get; private set; }
    public long RoleId { get; private set; }
    public bool IsDefault { get; private set; }

    private UserFactoryAccess() { }

    public static UserFactoryAccess Create(long userAccountId, long factoryId, long roleId, bool isDefault = false)
    {
        return new UserFactoryAccess
        {
            UserAccountId = userAccountId,
            FactoryId = factoryId,
            RoleId = roleId,
            IsDefault = isDefault
        };
    }

    public void ChangeRole(long roleId) => RoleId = roleId;

    public void SetDefault(bool isDefault) => IsDefault = isDefault;
}
