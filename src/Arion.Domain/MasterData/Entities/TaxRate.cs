using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.MasterData.Entities;

public sealed class TaxRate : AuditedEntity
{
    public long TaxCodeId { get; private set; }
    public decimal RatePercent { get; private set; }
    public DateOnly EffectiveFrom { get; private set; }
    public DateOnly? EffectiveTo { get; private set; }

    private TaxRate() { }

    public static TaxRate Create(long taxCodeId, decimal ratePercent, DateOnly effectiveFrom, DateOnly? effectiveTo = null)
    {
        ValidateDateRange(effectiveFrom, effectiveTo);
        return new TaxRate
        {
            TaxCodeId = taxCodeId,
            RatePercent = ratePercent,
            EffectiveFrom = effectiveFrom,
            EffectiveTo = effectiveTo
        };
    }

    public void Update(decimal ratePercent, DateOnly effectiveFrom, DateOnly? effectiveTo)
    {
        ValidateDateRange(effectiveFrom, effectiveTo);
        RatePercent = ratePercent;
        EffectiveFrom = effectiveFrom;
        EffectiveTo = effectiveTo;
    }

    private static void ValidateDateRange(DateOnly effectiveFrom, DateOnly? effectiveTo)
    {
        if (effectiveTo.HasValue && effectiveTo.Value < effectiveFrom)
        {
            throw new InvariantViolationException("TaxRate EffectiveTo must be on or after EffectiveFrom.");
        }
    }
}
