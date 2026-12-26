using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class Address : AuditedEntity
{
    public string Line1 { get; private set; } = null!;
    public string? Line2 { get; private set; }
    public long? RegionId { get; private set; }
    public string? PostalCode { get; private set; }
    public string? Notes { get; private set; }
    public bool IsSimulated { get; private set; }

    private Address() { }

    public static Address Create(
        string line1,
        string? line2 = null,
        long? regionId = null,
        string? postalCode = null,
        string? notes = null,
        bool isSimulated = false)
    {
        return new Address
        {
            Line1 = line1.Trim(),
            Line2 = line2?.Trim(),
            RegionId = regionId,
            PostalCode = postalCode?.Trim(),
            Notes = notes?.Trim(),
            IsSimulated = isSimulated
        };
    }

    public void Update(string line1, string? line2, long? regionId, string? postalCode, string? notes)
    {
        Line1 = line1.Trim();
        Line2 = line2?.Trim();
        RegionId = regionId;
        PostalCode = postalCode?.Trim();
        Notes = notes?.Trim();
    }
}
