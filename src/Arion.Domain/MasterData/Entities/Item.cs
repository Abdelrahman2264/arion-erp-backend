using System.Text.RegularExpressions;
using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.MasterData.Entities;

public sealed partial class Item : AuditedEntity
{
    [GeneratedRegex("^[A-Z0-9-]+$", RegexOptions.CultureInvariant)]
    private static partial Regex ItemCodeRegex();

    public string ItemCode { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public ItemType ItemType { get; private set; }
    public long UnitOfMeasureId { get; private set; }
    public bool IsBatchTracked { get; private set; }
    public bool IsSerialTracked { get; private set; }
    public long? TaxCategoryId { get; private set; }
    public string? Description { get; private set; }
    public bool IsActive { get; private set; } = true;
    public bool IsSimulated { get; private set; }

    private Item() { }

    public static Item Create(
        string itemCode,
        string name,
        ItemType itemType,
        long unitOfMeasureId,
        bool isBatchTracked,
        bool isSerialTracked,
        long? taxCategoryId = null,
        string? description = null,
        bool isSimulated = false)
    {
        var normalizedCode = NormalizeItemCode(itemCode);
        return new Item
        {
            ItemCode = normalizedCode,
            Name = name.Trim(),
            ItemType = itemType,
            UnitOfMeasureId = unitOfMeasureId,
            IsBatchTracked = isBatchTracked,
            IsSerialTracked = isSerialTracked,
            TaxCategoryId = taxCategoryId,
            Description = description?.Trim(),
            IsSimulated = isSimulated
        };
    }

    public void Update(
        string name,
        ItemType itemType,
        long unitOfMeasureId,
        bool isBatchTracked,
        bool isSerialTracked,
        long? taxCategoryId,
        string? description)
    {
        Name = name.Trim();
        ItemType = itemType;
        UnitOfMeasureId = unitOfMeasureId;
        IsBatchTracked = isBatchTracked;
        IsSerialTracked = isSerialTracked;
        TaxCategoryId = taxCategoryId;
        Description = description?.Trim();
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;

    private static string NormalizeItemCode(string itemCode)
    {
        var normalized = itemCode.Trim().ToUpperInvariant();
        if (!ItemCodeRegex().IsMatch(normalized))
        {
            throw new InvariantViolationException($"Item code '{itemCode}' must match ^[A-Z0-9-]+$.");
        }

        return normalized;
    }
}
