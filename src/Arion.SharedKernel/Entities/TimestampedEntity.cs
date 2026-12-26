namespace Arion.SharedKernel.Entities;

public abstract class TimestampedEntity
{
    public long Id { get; protected set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}