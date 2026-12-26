using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class Factory : AuditedEntity
{
    public long CompanyId { get; private set; }
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public long? AddressId { get; private set; }
    public bool IsActive { get; private set; } = true;
    public bool IsSimulated { get; private set; }

    private Factory() { }

    public static Factory Create(
        long companyId,
        string code,
        string name,
        long? addressId = null,
        bool isSimulated = false)
    {
        return new Factory
        {
            CompanyId = companyId,
            Code = code.Trim(),
            Name = name.Trim(),
            AddressId = addressId,
            IsSimulated = isSimulated
        };
    }

    public void Update(long companyId, string name, long? addressId)
    {
        CompanyId = companyId;
        Name = name.Trim();
        AddressId = addressId;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
