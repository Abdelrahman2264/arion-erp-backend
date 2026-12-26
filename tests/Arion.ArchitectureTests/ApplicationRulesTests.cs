using System.Reflection;
using System.Runtime.CompilerServices;

namespace Arion.ArchitectureTests;

public sealed class ApplicationRulesTests
{
    [Fact]
    public void RepositoryInterfacesHaveInfrastructureImplementations()
    {
        var infraTypes = Assemblies.Infrastructure.GetTypes()
            .Where(t => t.IsClass && !t.IsAbstract)
            .ToList();

        var repoInterfaces = Assemblies.Application.GetExportedTypes()
            .Where(t => t.IsInterface && t.Name.EndsWith("Repository", StringComparison.Ordinal))
            .ToList();

        var violations = new List<string>();

        foreach (var iface in repoInterfaces)
        {
            if (iface.Namespace is null || !iface.Namespace.StartsWith($"{Assemblies.ApplicationNamespace}.", StringComparison.Ordinal))
            {
                violations.Add($"{iface.FullName}: must live under '{Assemblies.ApplicationNamespace}.'");
            }

            if (!infraTypes.Any(t => iface.IsAssignableFrom(t)))
            {
                violations.Add($"{iface.FullName}: no implementing class found in Infrastructure");
            }
        }

        Assert.True(violations.Count == 0, $"Repository violations: {string.Join("; ", violations)}");
    }

    [Fact]
    public void ApplicationServiceImplementationsHaveNoEfCoreOrInfrastructureCtorParams()
    {
        var appClasses = Assemblies.Application.GetTypes()
            .Where(t => t.IsClass && !t.IsAbstract)
            .ToList();

        var serviceInterfaces = Assemblies.Application.GetExportedTypes()
            .Where(t => t.IsInterface
                && t.Name.StartsWith('I')
                && t.Name.EndsWith("Service", StringComparison.Ordinal))
            .ToList();

        var violations = new List<string>();

        foreach (var iface in serviceInterfaces)
        {
            foreach (var impl in appClasses.Where(t => iface.IsAssignableFrom(t)))
            {
                foreach (var ctor in impl.GetConstructors(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic))
                {
                    foreach (var param in ctor.GetParameters())
                    {
                        var ns = param.ParameterType.Namespace ?? string.Empty;
                        if (ns.StartsWith(Assemblies.EfCoreNamespace, StringComparison.Ordinal)
                            || ns.StartsWith(Assemblies.InfrastructureNamespace, StringComparison.Ordinal))
                        {
                            violations.Add($"{impl.FullName} ctor param '{param.Name}' ({param.ParameterType.FullName})");
                        }
                    }
                }
            }
        }

        Assert.True(violations.Count == 0, $"Service dependency violations: {string.Join("; ", violations)}");
    }

    [Fact]
    public void RequestClassesAreImmutableRecords()
    {
        var requestTypes = Assemblies.Application.GetTypes()
            .Where(t => t.IsClass && !t.IsAbstract && t.Name.EndsWith("Request", StringComparison.Ordinal))
            .ToList();

        var violations = new List<string>();

        foreach (var type in requestTypes)
        {
            var isRecord = type.GetMethod("<Clone>$", BindingFlags.Instance | BindingFlags.Public) is not null
                || type.GetProperty("EqualityContract", BindingFlags.Instance | BindingFlags.NonPublic) is not null;

            if (!isRecord)
            {
                violations.Add($"{type.FullName}: must be a record");
            }

            foreach (var prop in type.GetProperties(BindingFlags.Instance | BindingFlags.Public | BindingFlags.DeclaredOnly))
            {
                var setter = prop.GetSetMethod(nonPublic: false);
                if (setter is null)
                {
                    continue;
                }

                var isInit = setter.ReturnParameter.GetRequiredCustomModifiers()
                    .Contains(typeof(IsExternalInit));
                if (!isInit)
                {
                    violations.Add($"{type.FullName}.{prop.Name}: has a mutable public setter");
                }
            }
        }

        Assert.True(violations.Count == 0, $"Request DTO violations: {string.Join("; ", violations)}");
    }
}
