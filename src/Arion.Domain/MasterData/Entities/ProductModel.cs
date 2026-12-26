using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class ProductModel : AuditedEntity
{
    public long ItemId { get; private set; }
    public long ProductLineId { get; private set; }
    public string? SizeDescription { get; private set; }
    public int WarrantyMonths { get; private set; }
    public bool IsActive { get; private set; } = true;
    public bool IsSimulated { get; private set; }

    private ProductModel() { }

    public static ProductModel Create(
        long itemId,
        long productLineId,
        int warrantyMonths,
        string? sizeDescription = null,
        bool isSimulated = false)
    {
        return new ProductModel
        {
            ItemId = itemId,
            ProductLineId = productLineId,
            SizeDescription = sizeDescription?.Trim(),
            WarrantyMonths = warrantyMonths,
            IsSimulated = isSimulated
        };
    }

    public void Update(long productLineId, string? sizeDescription, int warrantyMonths)
    {
        ProductLineId = productLineId;
        SizeDescription = sizeDescription?.Trim();
        WarrantyMonths = warrantyMonths;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
