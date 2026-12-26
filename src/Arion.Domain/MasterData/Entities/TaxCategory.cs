using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class TaxCategory : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public bool IsActive { get; private set; } = true;

    private TaxCategory() { }

    public static TaxCategory Create(string code, string name)
    {
        return new TaxCategory
        {
            Code = code.Trim(),
            Name = name.Trim()
        };
    }

    public void Update(string name) => Name = name.Trim();

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
