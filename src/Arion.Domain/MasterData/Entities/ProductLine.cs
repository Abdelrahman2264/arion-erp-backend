using System.Text.RegularExpressions;
using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.MasterData.Entities;

public sealed partial class ProductLine : AuditedEntity
{
    [GeneratedRegex("^[A-Z]{2,6}$", RegexOptions.CultureInvariant)]
    private static partial Regex SerialPrefixRegex();

    public long ProductCategoryId { get; private set; }
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public string SerialPrefix { get; private set; } = null!;
    public bool IsActive { get; private set; } = true;

    private ProductLine() { }

    public static ProductLine Create(long productCategoryId, string code, string name, string serialPrefix)
    {
        var normalizedPrefix = NormalizeSerialPrefix(serialPrefix);
        return new ProductLine
        {
            ProductCategoryId = productCategoryId,
            Code = code.Trim(),
            Name = name.Trim(),
            SerialPrefix = normalizedPrefix
        };
    }

    public void Update(long productCategoryId, string name, string serialPrefix)
    {
        SerialPrefix = NormalizeSerialPrefix(serialPrefix);
        ProductCategoryId = productCategoryId;
        Name = name.Trim();
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;

    private static string NormalizeSerialPrefix(string serialPrefix)
    {
        var normalized = serialPrefix.Trim().ToUpperInvariant();
        if (!SerialPrefixRegex().IsMatch(normalized))
        {
            throw new InvariantViolationException($"ProductLine SerialPrefix '{serialPrefix}' must be 2 to 6 uppercase letters A-Z.");
        }

        return normalized;
    }
}
