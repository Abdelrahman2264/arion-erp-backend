using Arion.SharedKernel.Security;
using System.Reflection;
using System.Text.RegularExpressions;
using Arion.Application.Common.Security;
using Arion.Domain.Identity.Enums;
using Microsoft.AspNetCore.Mvc;

namespace Arion.Api.Authorization;

public static partial class PermissionDefinitionScanner
{
    private const int MaxCodeLength = 100;
    private const int MaxNameLength = 150;
    private const int MaxAreaLength = 50;

    [GeneratedRegex(@"^[a-z0-9]+(\.[a-z0-9_]+){2,}$", RegexOptions.CultureInvariant)]
    private static partial Regex CodePatternRegex();

    public static IReadOnlyList<PermissionDefinition> Scan(IEnumerable<Assembly> assemblies)
    {
        var controllerTypes = assemblies
            .SelectMany(a => a.GetTypes())
            .Where(t => !t.IsAbstract && typeof(ControllerBase).IsAssignableFrom(t));

        return ScanTypes(controllerTypes);
    }

    public static IReadOnlyList<PermissionDefinition> ScanTypes(IEnumerable<Type> controllerTypes)
    {
        var usagesByCode = new Dictionary<string, List<AttributeUsageRecord>>(StringComparer.Ordinal);
        var errors = new List<string>();

        foreach (var controllerType in controllerTypes)
        {
            if (controllerType.IsAbstract || !typeof(ControllerBase).IsAssignableFrom(controllerType))
            {
                continue;
            }

            foreach (var attr in controllerType.GetCustomAttributes<HasPermissionAttribute>(inherit: true))
            {
                RecordUsage(usagesByCode, attr, controllerType.Name, "<class>");
            }

            var methods = controllerType.GetMethods(BindingFlags.Instance | BindingFlags.Public | BindingFlags.DeclaredOnly);
            foreach (var method in methods)
            {
                foreach (var attr in method.GetCustomAttributes<HasPermissionAttribute>(inherit: true))
                {
                    RecordUsage(usagesByCode, attr, controllerType.Name, method.Name);
                }
            }
        }

        var definitions = new List<PermissionDefinition>();
        var areaKeys = new Dictionary<(string Module, string Area, PermissionAction Action), string>();

        foreach (var (code, usages) in usagesByCode)
        {
            var withMetadata = usages.Where(u => u.HasAnyMetadata).ToList();
            var locationSample = usages[0].Location;

            if (withMetadata.Count == 0)
            {
                errors.Add($"Code '{code}' ({locationSample}): Module, Action, and Name must be specified on at least one usage.");
                continue;
            }

            var first = withMetadata[0];
            var hasConflict = false;

            for (var i = 1; i < withMetadata.Count; i++)
            {
                var other = withMetadata[i];
                if (!MetadataEquals(first.Attribute, other.Attribute))
                {
                    errors.Add(
                        $"Code '{code}' has conflicting metadata between {first.Location} and {other.Location}.");
                    hasConflict = true;
                }
            }

            if (hasConflict)
            {
                continue;
            }

            var attr = first.Attribute;
            var codeValid = true;

            if (string.IsNullOrWhiteSpace(attr.Module))
            {
                errors.Add($"Code '{code}' ({first.Location}): Module is required.");
                codeValid = false;
            }

            if (!attr.HasAction)
            {
                errors.Add($"Code '{code}' ({first.Location}): Action must be explicitly set.");
                codeValid = false;
            }

            if (string.IsNullOrWhiteSpace(attr.Name))
            {
                errors.Add($"Code '{code}' ({first.Location}): Name is required.");
                codeValid = false;
            }

            if (code.Length > MaxCodeLength)
            {
                errors.Add($"Code '{code}' ({first.Location}): Code exceeds maximum length of {MaxCodeLength}.");
                codeValid = false;
            }

            if (!CodePatternRegex().IsMatch(code))
            {
                errors.Add($"Code '{code}' ({first.Location}): Code must match pattern ^[a-z0-9]+(\\.[a-z0-9_]+){{2,}}$.");
                codeValid = false;
            }

            if (!string.IsNullOrWhiteSpace(attr.Module))
            {
                var expectedPrefix = attr.Module.ToLowerInvariant() + ".";
                if (!code.StartsWith(expectedPrefix, StringComparison.Ordinal))
                {
                    errors.Add($"Code '{code}' ({first.Location}): Code must start with '{expectedPrefix}'.");
                    codeValid = false;
                }
            }

            if (!string.IsNullOrWhiteSpace(attr.Name) && attr.Name.Length > MaxNameLength)
            {
                errors.Add($"Code '{code}' ({first.Location}): Name exceeds maximum length of {MaxNameLength}.");
                codeValid = false;
            }

            if (attr.Area is not null && attr.Area.Length > MaxAreaLength)
            {
                errors.Add($"Code '{code}' ({first.Location}): Area exceeds maximum length of {MaxAreaLength}.");
                codeValid = false;
            }

            if (!codeValid)
            {
                continue;
            }

            var moduleUpper = attr.Module!.ToUpperInvariant();
            var areaKey = (moduleUpper, attr.Area ?? string.Empty, attr.Action);
            if (areaKeys.TryGetValue(areaKey, out var existingCode))
            {
                errors.Add(
                    $"Codes '{existingCode}' and '{code}' share the same (Module, Area, Action): ({moduleUpper}, {attr.Area ?? "<null>"}, {attr.Action}).");
                continue;
            }

            areaKeys[areaKey] = code;
            definitions.Add(new PermissionDefinition(
                code,
                moduleUpper,
                attr.Area,
                attr.Action,
                attr.Name!,
                attr.Description,
                attr.IsBusinessRecordPermission));
        }

        if (errors.Count > 0)
        {
            throw new InvalidOperationException(
                "Permission attribute validation failed:" + Environment.NewLine + string.Join(Environment.NewLine, errors));
        }

        return definitions;
    }

    private static void RecordUsage(
        Dictionary<string, List<AttributeUsageRecord>> usagesByCode,
        HasPermissionAttribute attr,
        string controllerName,
        string actionName)
    {
        if (!usagesByCode.TryGetValue(attr.Code, out var list))
        {
            list = [];
            usagesByCode[attr.Code] = list;
        }

        var hasAnyMetadata = !string.IsNullOrWhiteSpace(attr.Module)
            || !string.IsNullOrWhiteSpace(attr.Area)
            || attr.HasAction
            || !string.IsNullOrWhiteSpace(attr.Name)
            || !string.IsNullOrWhiteSpace(attr.Description)
            || attr.IsBusinessRecordPermission;

        list.Add(new AttributeUsageRecord(attr, $"{controllerName}.{actionName}", hasAnyMetadata));
    }

    private static bool MetadataEquals(HasPermissionAttribute a, HasPermissionAttribute b) =>
        string.Equals(a.Module, b.Module, StringComparison.OrdinalIgnoreCase)
        && string.Equals(a.Area, b.Area, StringComparison.Ordinal)
        && a.RawAction == b.RawAction
        && string.Equals(a.Name, b.Name, StringComparison.Ordinal)
        && string.Equals(a.Description, b.Description, StringComparison.Ordinal)
        && a.IsBusinessRecordPermission == b.IsBusinessRecordPermission;

    private sealed record AttributeUsageRecord(HasPermissionAttribute Attribute, string Location, bool HasAnyMetadata);
}

