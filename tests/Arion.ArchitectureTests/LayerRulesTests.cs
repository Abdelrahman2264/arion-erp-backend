using NetArchTest.Rules;

namespace Arion.ArchitectureTests;

public sealed class LayerRulesTests
{
    [Fact]
    public void SharedKernelHasNoOuterOrEfCoreDependencies()
    {
        var result = Types.InAssembly(Assemblies.SharedKernel)
            .ShouldNot()
            .HaveDependencyOnAny(
                Assemblies.DomainNamespace,
                Assemblies.ApplicationNamespace,
                Assemblies.InfrastructureNamespace,
                Assemblies.ApiNamespace,
                Assemblies.EfCoreNamespace)
            .GetResult();

        Assert.True(result.IsSuccessful, FormatFailure("SharedKernel forbidden dependencies", result));
    }

    [Fact]
    public void DomainHasNoOuterOrFrameworkDependencies()
    {
        var result = Types.InAssembly(Assemblies.Domain)
            .ShouldNot()
            .HaveDependencyOnAny(
                Assemblies.ApplicationNamespace,
                Assemblies.InfrastructureNamespace,
                Assemblies.ApiNamespace,
                Assemblies.EfCoreNamespace,
                "Microsoft.AspNetCore",
                "FluentValidation")
            .GetResult();

        Assert.True(result.IsSuccessful, FormatFailure("Domain forbidden dependencies", result));
    }

    [Fact]
    public void ApplicationHasNoInfrastructureApiOrEfCoreDependencies()
    {
        var result = Types.InAssembly(Assemblies.Application)
            .ShouldNot()
            .HaveDependencyOnAny(
                Assemblies.InfrastructureNamespace,
                Assemblies.ApiNamespace,
                Assemblies.EfCoreNamespace)
            .GetResult();

        Assert.True(result.IsSuccessful, FormatFailure("Application forbidden dependencies", result));
    }

    [Fact]
    public void InfrastructureHasNoApiDependencies()
    {
        var result = Types.InAssembly(Assemblies.Infrastructure)
            .ShouldNot()
            .HaveDependencyOnAny(Assemblies.ApiNamespace)
            .GetResult();

        Assert.True(result.IsSuccessful, FormatFailure("Infrastructure forbidden dependencies", result));
    }

    [Fact]
    public void ApiControllersHaveNoInfrastructureOrEfCoreDependencies()
    {
        var result = Types.InAssembly(Assemblies.Api)
            .That()
            .ResideInNamespaceStartingWith($"{Assemblies.ApiNamespace}.Controllers")
            .ShouldNot()
            .HaveDependencyOnAny(
                Assemblies.InfrastructureNamespace,
                Assemblies.EfCoreNamespace)
            .GetResult();

        Assert.True(result.IsSuccessful, FormatFailure("Api Controllers forbidden dependencies", result));
    }

    private static string FormatFailure(string rule, TestResult result)
    {
        var names = result.FailingTypeNames is { Count: > 0 }
            ? string.Join(", ", result.FailingTypeNames)
            : "<none reported>";
        return $"{rule}. Failing types: {names}";
    }
}
