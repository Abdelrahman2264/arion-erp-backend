using Arion.Domain.MasterData.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class Region : AuditedEntity
{
    public long? ParentRegionId { get; private set; }
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public RegionType RegionType { get; private set; }
    public bool IsActive { get; private set; } = true;

    private Region() { }

    public static Region Create(string code, string name, RegionType regionType, long? parentRegionId = null)
    {
        return new Region
        {
            ParentRegionId = parentRegionId,
            Code = code.Trim(),
            Name = name.Trim(),
            RegionType = regionType
        };
    }

    public void Update(string name, RegionType regionType, long? parentRegionId)
    {
        Name = name.Trim();
        RegionType = regionType;
        ParentRegionId = parentRegionId;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
