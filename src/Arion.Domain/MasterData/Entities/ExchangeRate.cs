using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class ExchangeRate : AuditedEntity
{
    public long CurrencyId { get; private set; }
    public DateOnly RateDate { get; private set; }
    public decimal RateToBase { get; private set; }

    private ExchangeRate() { }

    public static ExchangeRate Create(long currencyId, DateOnly rateDate, decimal rateToBase)
    {
        return new ExchangeRate
        {
            CurrencyId = currencyId,
            RateDate = rateDate,
            RateToBase = rateToBase
        };
    }

    public void Update(decimal rateToBase) => RateToBase = rateToBase;
}
