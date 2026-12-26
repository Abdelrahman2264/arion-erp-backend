using Arion.SharedKernel.Entities;

namespace Arion.Domain.MasterData.Entities;

public sealed class CodeValue : AuditedEntity
{
    public long CodeListId { get; private set; }
    public string Code { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public int SortOrder { get; private set; }
    public bool IsActive { get; private set; } = true;

    private CodeValue() { }

    public static CodeValue Create(long codeListId, string code, string name, int sortOrder)
    {
        return new CodeValue
        {
            CodeListId = codeListId,
            Code = code.Trim(),
            Name = name.Trim(),
            SortOrder = sortOrder
        };
    }

    public void Update(string name, int sortOrder)
    {
        Name = name.Trim();
        SortOrder = sortOrder;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;
}
