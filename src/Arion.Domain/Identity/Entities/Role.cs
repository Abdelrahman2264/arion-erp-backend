using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class Role : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public string? Description { get; private set; }
    public RolePlatform Platform { get; private set; }
    public bool IsSystemDefault { get; private set; }
    public bool IsManagerRole { get; private set; }
    public int SortOrder { get; private set; }
    public bool IsActive { get; private set; } = true;

    private Role() { }

    public static Role Create(
        string code,
        string name,
        RolePlatform platform,
        bool isManagerRole,
        int sortOrder,
        string? description = null,
        bool isSystemDefault = false)
    {
        return new Role
        {
            Code = code,
            Name = name,
            Description = description,
            Platform = platform,
            IsSystemDefault = isSystemDefault,
            IsManagerRole = isManagerRole,
            SortOrder = sortOrder
        };
    }

    public void Update(string name, string? description, RolePlatform platform, bool isManagerRole, int sortOrder)
    {
        Name = name;
        Description = description;
        Platform = platform;
        IsManagerRole = isManagerRole;
        SortOrder = sortOrder;
    }

    public bool AllowsPlatform(SessionPlatform platform) =>
        Platform == RolePlatform.All || (Platform, platform) switch
        {
            (RolePlatform.Web, SessionPlatform.Web) => true,
            (RolePlatform.Flutter, SessionPlatform.Mobile) => true,
            (RolePlatform.Portal, SessionPlatform.Portal) => true,
            (RolePlatform.Web, SessionPlatform.Desktop) => true,
            _ => false
        };

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
