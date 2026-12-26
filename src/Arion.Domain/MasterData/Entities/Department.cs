using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class Department : AuditedEntity
{
    public long FactoryId { get; private set; }
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public bool IsActive { get; private set; } = true;
    public bool IsSimulated { get; private set; }

    private Department() { }

    public static Department Create(long factoryId, string code, string name, bool isSimulated = false)
    {
        return new Department
        {
            FactoryId = factoryId,
            Code = code.Trim(),
            Name = name.Trim(),
            IsSimulated = isSimulated
        };
    }

    public void Update(long factoryId, string name)
    {
        FactoryId = factoryId;
        Name = name.Trim();
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
