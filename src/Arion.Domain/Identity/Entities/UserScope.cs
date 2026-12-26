using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.Identity.Entities;

public sealed class UserScope : AuditedEntity
{
    public long UserAccountId { get; private set; }
    public long? GlobalRoleId { get; private set; }
    public ScopeMode ScopeMode { get; private set; }

    private UserScope() { }

    public static UserScope CreateOwnFactory(long userAccountId)
    {
        return new UserScope
        {
            UserAccountId = userAccountId,
            GlobalRoleId = null,
            ScopeMode = ScopeMode.OwnFactory
        };
    }

    public static UserScope CreateAllFactories(long userAccountId, long globalRoleId)
    {
        if (globalRoleId <= 0)
        {
            throw new InvariantViolationException("AllFactories scope requires a valid GlobalRoleId.");
        }

        return new UserScope
        {
            UserAccountId = userAccountId,
            GlobalRoleId = globalRoleId,
            ScopeMode = ScopeMode.AllFactories
        };
    }

    public void SwitchToOwnFactory()
    {
        ScopeMode = ScopeMode.OwnFactory;
        GlobalRoleId = null;
    }

    public void SwitchToAllFactories(long globalRoleId)
    {
        if (globalRoleId <= 0)
        {
            throw new InvariantViolationException("AllFactories scope requires a valid GlobalRoleId.");
        }

        ScopeMode = ScopeMode.AllFactories;
        GlobalRoleId = globalRoleId;
    }
}
