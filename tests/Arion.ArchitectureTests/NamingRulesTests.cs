namespace Arion.ArchitectureTests;

public sealed class NamingRulesTests
{
    private static List<Type> GetAllProductionTypes() =>
        new[]
            {
                Assemblies.SharedKernel,
                Assemblies.Domain,
                Assemblies.Application,
                Assemblies.Infrastructure,
                Assemblies.Api
            }
            .SelectMany(a => a.GetTypes())
            .Where(t => !t.Name.StartsWith('<') && !t.IsNestedPrivate)
            .ToList();

    [Fact]
    public void RequestTypesFollowNamingConvention()
    {
        var violations = GetAllProductionTypes()
            .Where(t => t.Namespace is not null && t.Namespace.EndsWith(".Requests", StringComparison.Ordinal))
            .Where(t => !t.Name.EndsWith("Request", StringComparison.Ordinal)
                && !t.Name.EndsWith("Filter", StringComparison.Ordinal))
            .Select(t => t.FullName ?? t.Name)
            .ToList();

        Assert.True(
            violations.Count == 0,
            $"Types in '.Requests' must end with 'Request' or 'Filter': {string.Join(", ", violations)}");
    }

    [Fact]
    public void ResponseTypesFollowNamingConvention()
    {
        var violations = GetAllProductionTypes()
            .Where(t => t.Namespace is not null && t.Namespace.EndsWith(".Responses", StringComparison.Ordinal))
            .Where(t => !t.Name.EndsWith("Response", StringComparison.Ordinal)
                && !t.Name.EndsWith("ListItem", StringComparison.Ordinal))
            .Select(t => t.FullName ?? t.Name)
            .ToList();

        Assert.True(
            violations.Count == 0,
            $"Types in '.Responses' must end with 'Response' or 'ListItem': {string.Join(", ", violations)}");
    }

    [Fact]
    public void ValidatorTypesFollowNamingConvention()
    {
        var violations = GetAllProductionTypes()
            .Where(t => t.Namespace is not null && t.Namespace.EndsWith(".Validators", StringComparison.Ordinal))
            .Where(t => !t.Name.EndsWith("Validator", StringComparison.Ordinal))
            .Select(t => t.FullName ?? t.Name)
            .ToList();

        Assert.True(
            violations.Count == 0,
            $"Types in '.Validators' must end with 'Validator': {string.Join(", ", violations)}");
    }

    [Fact]
    public void InterfacesStartWithI()
    {
        var violations = GetAllProductionTypes()
            .Where(t => t.IsInterface && !t.Name.StartsWith('I'))
            .Select(t => t.FullName ?? t.Name)
            .ToList();

        Assert.True(
            violations.Count == 0,
            $"Interfaces must start with 'I': {string.Join(", ", violations)}");
    }
}
