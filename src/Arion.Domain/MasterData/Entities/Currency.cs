using System.Text.RegularExpressions;
using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.MasterData.Entities;

public sealed partial class Currency : AuditedEntity
{
    [GeneratedRegex("^[A-Z]{3}$", RegexOptions.CultureInvariant)]
    private static partial Regex CodeRegex();

    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public string Symbol { get; private set; } = null!;
    public byte DecimalPlaces { get; private set; }
    public bool IsBase { get; private set; }
    public bool IsActive { get; private set; } = true;

    private Currency() { }

    public static Currency Create(string code, string name, string symbol, byte decimalPlaces, bool isBase)
    {
        var normalizedCode = NormalizeCode(code);
        return new Currency
        {
            Code = normalizedCode,
            Name = name.Trim(),
            Symbol = symbol.Trim(),
            DecimalPlaces = decimalPlaces,
            IsBase = isBase
        };
    }

    public void Update(string name, string symbol, byte decimalPlaces, bool isBase)
    {
        Name = name.Trim();
        Symbol = symbol.Trim();
        DecimalPlaces = decimalPlaces;
        IsBase = isBase;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;

    private static string NormalizeCode(string code)
    {
        var normalized = code.Trim().ToUpperInvariant();
        if (!CodeRegex().IsMatch(normalized))
        {
            throw new InvariantViolationException($"Currency code '{code}' must be exactly 3 uppercase letters A-Z.");
        }

        return normalized;
    }
}
