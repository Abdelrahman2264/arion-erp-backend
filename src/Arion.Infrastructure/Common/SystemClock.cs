using Arion.SharedKernel.Abstractions;

namespace Arion.Infrastructure.Common;

public sealed class SystemClock : IClock
{
    public DateTime UtcNow => DateTime.UtcNow;
}
