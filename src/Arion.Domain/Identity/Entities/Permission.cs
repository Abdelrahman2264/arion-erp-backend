using Arion.SharedKernel.Security;
using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class Permission : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public long AppModuleId { get; private set; }
    public string? FunctionArea { get; private set; }
    public PermissionAction Action { get; private set; }
    public bool IsBusinessRecordPermission { get; private set; }
    public string? Description { get; private set; }
    public bool IsActive { get; private set; } = true;

    private Permission() { }

    public static Permission Create(
        string code,
        long appModuleId,
        string? functionArea,
        PermissionAction action,
        bool isBusinessRecordPermission,
        string? description = null)
    {
        return new Permission
        {
            Code = code,
            AppModuleId = appModuleId,
            FunctionArea = functionArea,
            Action = action,
            IsBusinessRecordPermission = isBusinessRecordPermission,
            Description = description
        };
    }

    public void UpdateDescription(string? description) => Description = description;

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}

