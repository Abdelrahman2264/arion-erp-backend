using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class CodeList : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public string? Description { get; private set; }
    public bool IsSystemList { get; private set; }
    public bool IsActive { get; private set; } = true;

    private CodeList() { }

    public static CodeList Create(string code, string name, bool isSystemList, string? description = null)
    {
        return new CodeList
        {
            Code = code.Trim(),
            Name = name.Trim(),
            Description = description?.Trim(),
            IsSystemList = isSystemList
        };
    }

    public void Update(string name, string? description)
    {
        Name = name.Trim();
        Description = description?.Trim();
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
