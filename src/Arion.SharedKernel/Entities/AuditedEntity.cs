namespace Arion.SharedKernel.Entities;

public abstract class AuditedEntity : IAuditable, ISoftDeletable
{
    public long Id { get; protected set; }
    public byte[] RowVersion { get; protected set; } = [];

    public DateTime CreatedAt { get; set; }
    public long CreatedById { get; set; }
    public DateTime? UpdatedAt { get; set; }
    public long? UpdatedById { get; set; }

    public bool IsDeleted { get; set; }
    public DateTime? DeletedAt { get; set; }
    public long? DeletedById { get; set; }
}