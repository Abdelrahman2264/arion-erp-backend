namespace Arion.SharedKernel.Entities;

public interface IAuditable
{
    DateTime CreatedAt { get; set; }
    long CreatedById { get; set; }
    DateTime? UpdatedAt { get; set; }
    long? UpdatedById { get; set; }
}