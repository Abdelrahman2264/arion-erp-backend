using Arion.SharedKernel.Security;
using Arion.Domain.Identity.Enums;
using Microsoft.AspNetCore.Authorization;

namespace Arion.Api.Authorization;

[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = true)]
public sealed class HasPermissionAttribute(string code) : AuthorizeAttribute(PolicyPrefix + code)
{
    public const string PolicyPrefix = "perm:";

    private PermissionAction? _action;

    public string Code { get; } = code;

    public string? Module { get; set; }

    public string? Area { get; set; }

    public PermissionAction Action
    {
        get => _action ?? default;
        set => _action = value;
    }

    internal bool HasAction => _action.HasValue;

    internal PermissionAction? RawAction => _action;

    public string? Name { get; set; }

    public string? Description { get; set; }

    public bool IsBusinessRecordPermission { get; set; }
}

