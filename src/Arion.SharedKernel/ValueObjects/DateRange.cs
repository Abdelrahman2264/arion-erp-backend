namespace Arion.SharedKernel.ValueObjects;

public readonly record struct DateRange
{
    public DateOnly From { get; }
    public DateOnly To { get; }

    public DateRange(DateOnly from, DateOnly to)
    {
        if (to < from)
            throw new ArgumentException("'To' cannot be before 'From'.", nameof(to));
        From = from;
        To = to;
    }

    public bool Contains(DateOnly date) => date >= From && date <= To;
}