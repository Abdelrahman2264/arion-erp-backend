namespace Arion.SharedKernel.Events;

public interface IDomainEvent
{
    DateTime OccurredAt { get; }
}