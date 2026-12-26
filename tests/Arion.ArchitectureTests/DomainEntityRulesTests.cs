using System.Reflection;
using System.Runtime.CompilerServices;
using Arion.SharedKernel.Entities;

namespace Arion.ArchitectureTests;

public sealed class DomainEntityRulesTests
{
    private static List<Type> GetDomainEntities() =>
        Assemblies.Domain.GetExportedTypes()
            .Where(t => t.IsClass && !t.IsAbstract && IsEntityType(t))
            .ToList();

    [Fact]
    public void DeclaredPropertiesHaveNonPublicNonInitSetters()
    {
        var violations = new List<string>();

        foreach (var entity in GetDomainEntities())
        {
            foreach (var prop in entity.GetProperties(BindingFlags.Instance | BindingFlags.Public | BindingFlags.DeclaredOnly))
            {
                var setter = prop.GetSetMethod(nonPublic: true);
                if (setter is null)
                {
                    continue;
                }

                if (setter.IsPublic)
                {
                    violations.Add($"{entity.Name}.{prop.Name} has a public setter");
                }

                var isInit = setter.ReturnParameter.GetRequiredCustomModifiers()
                    .Contains(typeof(IsExternalInit));
                if (isInit)
                {
                    violations.Add($"{entity.Name}.{prop.Name} has an init setter");
                }
            }
        }

        Assert.True(violations.Count == 0, $"Entity setter violations: {string.Join("; ", violations)}");
    }

    [Fact]
    public void EntitiesHaveNoNavigationProperties()
    {
        var violations = new List<string>();

        foreach (var entity in GetDomainEntities())
        {
            foreach (var prop in entity.GetProperties(BindingFlags.Instance | BindingFlags.Public | BindingFlags.DeclaredOnly))
            {
                if (ContainsEntityType(prop.PropertyType))
                {
                    violations.Add($"{entity.Name}.{prop.Name} ({prop.PropertyType.Name})");
                }
            }
        }

        Assert.True(violations.Count == 0, $"Navigation property violations: {string.Join("; ", violations)}");
    }

    [Fact]
    public void EntitiesHavePrivateParameterlessConstructorAndNoPublicConstructors()
    {
        var violations = new List<string>();

        foreach (var entity in GetDomainEntities())
        {
            var publicCtors = entity.GetConstructors(BindingFlags.Instance | BindingFlags.Public);
            if (publicCtors.Length > 0)
            {
                violations.Add($"{entity.Name} has public constructor(s)");
            }

            var privateParameterless = entity.GetConstructor(
                BindingFlags.Instance | BindingFlags.NonPublic,
                binder: null,
                Type.EmptyTypes,
                modifiers: null);
            if (privateParameterless is null)
            {
                violations.Add($"{entity.Name} is missing a non-public parameterless constructor");
            }
        }

        Assert.True(violations.Count == 0, $"Entity constructor violations: {string.Join("; ", violations)}");
    }

    [Fact]
    public void EntitiesLiveInModuleEntitiesNamespace()
    {
        var violations = GetDomainEntities()
            .Where(t => t.Namespace is null
                || !t.Namespace.StartsWith($"{Assemblies.DomainNamespace}.", StringComparison.Ordinal)
                || !t.Namespace.EndsWith(".Entities", StringComparison.Ordinal))
            .Select(t => t.FullName ?? t.Name)
            .ToList();

        Assert.True(violations.Count == 0, $"Entity namespace violations: {string.Join(", ", violations)}");
    }

    [Fact]
    public void EntitiesHaveNoVirtualDeclaredPropertiesOrMethods()
    {
        var violations = new List<string>();

        foreach (var entity in GetDomainEntities())
        {
            foreach (var prop in entity.GetProperties(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly))
            {
                var getter = prop.GetGetMethod(nonPublic: true);
                var setter = prop.GetSetMethod(nonPublic: true);
                if ((getter is not null && getter.IsVirtual && !getter.IsFinal)
                    || (setter is not null && setter.IsVirtual && !setter.IsFinal))
                {
                    violations.Add($"{entity.Name}.{prop.Name} (virtual property)");
                }
            }

            foreach (var method in entity.GetMethods(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly))
            {
                if (method.IsSpecialName)
                {
                    continue;
                }

                if (method.IsVirtual && !method.IsFinal)
                {
                    violations.Add($"{entity.Name}.{method.Name} (virtual method)");
                }
            }
        }

        Assert.True(violations.Count == 0, $"Virtual member violations: {string.Join("; ", violations)}");
    }

    private static bool IsEntityType(Type type) =>
        typeof(AuditedEntity).IsAssignableFrom(type) || typeof(TimestampedEntity).IsAssignableFrom(type);

    private static bool ContainsEntityType(Type type)
    {
        if (IsEntityType(type))
        {
            return true;
        }

        if (type == typeof(string))
        {
            return false;
        }

        if (type.IsArray)
        {
            return ContainsEntityType(type.GetElementType()!);
        }

        if (type.IsGenericType)
        {
            foreach (var arg in type.GetGenericArguments())
            {
                if (ContainsEntityType(arg))
                {
                    return true;
                }
            }
        }

        return false;
    }
}
