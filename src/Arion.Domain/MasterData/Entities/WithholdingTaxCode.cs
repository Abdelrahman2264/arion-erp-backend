using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class WithholdingTaxCode : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public decimal RatePercent { get; private set; }
    public TaxAppliesTo AppliesTo { get; private set; }
    public long WithholdingAccountId { get; private set; }
    public bool IsActive { get; private set; } = true;
    public bool IsSimulated { get; private set; }

    private WithholdingTaxCode() { }

    public static WithholdingTaxCode Create(
        string code,
        string name,
        decimal ratePercent,
        TaxAppliesTo appliesTo,
        long withholdingAccountId,
        bool isSimulated = false)
    {
        return new WithholdingTaxCode
        {
            Code = code.Trim(),
            Name = name.Trim(),
            RatePercent = ratePercent,
            AppliesTo = appliesTo,
            WithholdingAccountId = withholdingAccountId,
            IsSimulated = isSimulated
        };
    }

    public void Update(string name, decimal ratePercent, TaxAppliesTo appliesTo, long withholdingAccountId)
    {
        Name = name.Trim();
        RatePercent = ratePercent;
        AppliesTo = appliesTo;
        WithholdingAccountId = withholdingAccountId;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
