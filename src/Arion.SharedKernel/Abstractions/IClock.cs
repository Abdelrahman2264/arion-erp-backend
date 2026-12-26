namespace Arion.SharedKernel.Abstractions;

public interface IClock
{
    DateTime UtcNow { get; }
}