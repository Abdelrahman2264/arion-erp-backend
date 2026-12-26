using Arion.SharedKernel.Security;
using Arion.Domain.Identity.Enums;

namespace Arion.Application.Common.Security;

public sealed record PermissionDefinition(
    string Code,
    string ModuleCode,
    string? Area,
    PermissionAction Action,
    string Name,
    string? Description,
    bool IsBusinessRecordPermission)
{
    private const int MaxDescriptionLength = 300;

    public string DescriptionText
    {
        get
        {
            var text = string.IsNullOrWhiteSpace(Description)
                ? Name
                : $"{Name}: {Description}";
            return text.Length > MaxDescriptionLength
                ? text[..MaxDescriptionLength]
                : text;
        }
    }
}

