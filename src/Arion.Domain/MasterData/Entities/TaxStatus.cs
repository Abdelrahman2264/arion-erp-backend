using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class TaxStatus : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public TaxAppliesTo AppliesTo { get; private set; }
    public bool IsActive { get; private set; } = true;

    private TaxStatus() { }

    public static TaxStatus Create(string code, string name, TaxAppliesTo appliesTo)
    {
        return new TaxStatus
        {
            Code = code.Trim(),
            Name = name.Trim(),
            AppliesTo = appliesTo
        };
    }

    public void Update(string name, TaxAppliesTo appliesTo)
    {
        Name = name.Trim();
        AppliesTo = appliesTo;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
