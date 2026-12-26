using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class TaxCode : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public TaxType TaxType { get; private set; }
    public long? OutputAccountId { get; private set; }
    public long? InputAccountId { get; private set; }
    public bool IsActive { get; private set; } = true;
    public bool IsSimulated { get; private set; }

    private TaxCode() { }

    public static TaxCode Create(
        string code,
        string name,
        TaxType taxType,
        long? outputAccountId = null,
        long? inputAccountId = null,
        bool isSimulated = false)
    {
        return new TaxCode
        {
            Code = code.Trim(),
            Name = name.Trim(),
            TaxType = taxType,
            OutputAccountId = outputAccountId,
            InputAccountId = inputAccountId,
            IsSimulated = isSimulated
        };
    }

    public void Update(string name, TaxType taxType, long? outputAccountId, long? inputAccountId)
    {
        Name = name.Trim();
        TaxType = taxType;
        OutputAccountId = outputAccountId;
        InputAccountId = inputAccountId;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
