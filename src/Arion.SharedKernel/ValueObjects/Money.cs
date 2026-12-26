namespace Arion.SharedKernel.ValueObjects;

public sealed record Money(decimal Amount, string CurrencyCode, decimal Rate)
{
    public decimal BaseAmount => Amount * Rate;
}