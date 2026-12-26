using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class UnitOfMeasure : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public string? Symbol { get; private set; }
    public byte DecimalPlaces { get; private set; }
    public bool IsActive { get; private set; } = true;

    private UnitOfMeasure() { }

    public static UnitOfMeasure Create(string code, string name, byte decimalPlaces, string? symbol = null)
    {
        return new UnitOfMeasure
        {
            Code = code.Trim(),
            Name = name.Trim(),
            Symbol = symbol?.Trim(),
            DecimalPlaces = decimalPlaces
        };
    }

    public void Update(string name, byte decimalPlaces, string? symbol)
    {
        Name = name.Trim();
        DecimalPlaces = decimalPlaces;
        Symbol = symbol?.Trim();
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
