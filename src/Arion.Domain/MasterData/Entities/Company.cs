using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class Company : AuditedEntity
{
    public string LegalName { get; private set; } = null!;
    public string? TradeName { get; private set; }
    public string TaxNumber { get; private set; } = null!;
    public string? CommercialRegisterNo { get; private set; }
    public long? AddressId { get; private set; }
    public string? Phone { get; private set; }
    public string? Email { get; private set; }
    public long? LogoAttachmentId { get; private set; }
    public bool IsActive { get; private set; } = true;
    public bool IsSimulated { get; private set; }

    private Company() { }

    public static Company Create(
        string legalName,
        string taxNumber,
        string? tradeName = null,
        string? commercialRegisterNo = null,
        long? addressId = null,
        string? phone = null,
        string? email = null,
        long? logoAttachmentId = null,
        bool isSimulated = false)
    {
        return new Company
        {
            LegalName = legalName.Trim(),
            TradeName = tradeName?.Trim(),
            TaxNumber = taxNumber.Trim(),
            CommercialRegisterNo = commercialRegisterNo?.Trim(),
            AddressId = addressId,
            Phone = phone?.Trim(),
            Email = email?.Trim(),
            LogoAttachmentId = logoAttachmentId,
            IsSimulated = isSimulated
        };
    }

    public void Update(
        string legalName,
        string? tradeName,
        string taxNumber,
        string? commercialRegisterNo,
        long? addressId,
        string? phone,
        string? email,
        long? logoAttachmentId)
    {
        LegalName = legalName.Trim();
        TradeName = tradeName?.Trim();
        TaxNumber = taxNumber.Trim();
        CommercialRegisterNo = commercialRegisterNo?.Trim();
        AddressId = addressId;
        Phone = phone?.Trim();
        Email = email?.Trim();
        LogoAttachmentId = logoAttachmentId;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
