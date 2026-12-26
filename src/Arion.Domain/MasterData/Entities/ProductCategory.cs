using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class ProductCategory : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public bool IsActive { get; private set; } = true;

    private ProductCategory() { }

    public static ProductCategory Create(string code, string name)
    {
        return new ProductCategory
        {
            Code = code.Trim(),
            Name = name.Trim()
        };
    }

    public void Update(string name) => Name = name.Trim();

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
