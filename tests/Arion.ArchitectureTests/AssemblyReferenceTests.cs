using System.Reflection;

namespace Arion.ArchitectureTests;

public sealed class AssemblyReferenceTests
{
    [Fact]
    public void SharedKernelReferencesNoArionAssemblies() =>
        AssertAllowedArionReferences(Assemblies.SharedKernel, []);

    [Fact]
    public void DomainReferencesOnlyAllowedArionAssemblies() =>
        AssertAllowedArionReferences(Assemblies.Domain, ["Arion.SharedKernel"]);

    [Fact]
    public void ApplicationReferencesOnlyAllowedArionAssemblies() =>
        AssertAllowedArionReferences(Assemblies.Application, ["Arion.Domain", "Arion.SharedKernel"]);

    [Fact]
    public void InfrastructureReferencesOnlyAllowedArionAssemblies() =>
        AssertAllowedArionReferences(
            Assemblies.Infrastructure,
            ["Arion.Application", "Arion.Domain", "Arion.SharedKernel"]);

    [Fact]
    public void ApiReferencesOnlyAllowedArionAssemblies() =>
        AssertAllowedArionReferences(
            Assemblies.Api,
            ["Arion.Application", "Arion.Infrastructure", "Arion.SharedKernel"]);

    [Fact]
    public void InnerLayersDoNotReferenceEfCoreAssemblies()
    {
        var offenders = new List<string>();
        foreach (var assembly in new[] { Assemblies.SharedKernel, Assemblies.Domain, Assemblies.Application })
        {
            var efRefs = assembly.GetReferencedAssemblies()
                .Where(r => r.Name is not null && r.Name.StartsWith(Assemblies.EfCoreNamespace, StringComparison.Ordinal))
                .Select(r => $"{assembly.GetName().Name} -> {r.Name}");
            offenders.AddRange(efRefs);
        }

        Assert.True(offenders.Count == 0, $"Forbidden EF Core assembly references: {string.Join(", ", offenders)}");
    }

    private static void AssertAllowedArionReferences(Assembly assembly, string[] allowed)
    {
        var allowedSet = new HashSet<string>(allowed, StringComparer.Ordinal);
        var unexpected = assembly.GetReferencedAssemblies()
            .Select(r => r.Name)
            .Where(name => name is not null && name.StartsWith("Arion.", StringComparison.Ordinal) && !allowedSet.Contains(name))
            .ToList();

        Assert.True(
            unexpected.Count == 0,
            $"{assembly.GetName().Name} references forbidden Arion assemblies: {string.Join(", ", unexpected)}");
    }
}
