using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class TaxDeterminationRule : AuditedEntity
{
    public long TaxCategoryId { get; private set; }
    public long TaxStatusId { get; private set; }
    public TaxDirection Direction { get; private set; }
    public long TaxCodeId { get; private set; }
    public bool IsActive { get; private set; } = true;

    private TaxDeterminationRule() { }

    public static TaxDeterminationRule Create(long taxCategoryId, long taxStatusId, TaxDirection direction, long taxCodeId)
    {
        return new TaxDeterminationRule
        {
            TaxCategoryId = taxCategoryId,
            TaxStatusId = taxStatusId,
            Direction = direction,
            TaxCodeId = taxCodeId
        };
    }

    public void Update(long taxCodeId) => TaxCodeId = taxCodeId;

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
