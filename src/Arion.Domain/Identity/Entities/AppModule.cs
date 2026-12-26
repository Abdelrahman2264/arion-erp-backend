using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class AppModule : AuditedEntity
{
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public int SortOrder { get; private set; }
    public string? Description { get; private set; }
    public bool IsActive { get; private set; } = true;

    private AppModule() { }

    public static AppModule Create(string code, string name, int sortOrder, string? description = null)
    {
        return new AppModule
        {
            Code = code,
            Name = name,
            SortOrder = sortOrder,
            Description = description
        };
    }

    public void Update(string name, int sortOrder, string? description)
    {
        Name = name;
        SortOrder = sortOrder;
        Description = description;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
