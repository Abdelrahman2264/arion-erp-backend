using System.Reflection;
using Arion.SharedKernel.Entities;
using Asp.Versioning;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Arion.ArchitectureTests;

public sealed class ControllerRulesTests
{
    private static List<Type> GetControllers() =>
        Assemblies.Api.GetTypes()
            .Where(t => t.IsClass && !t.IsAbstract && typeof(ControllerBase).IsAssignableFrom(t))
            .ToList();

    [Fact]
    public void ControllersFollowNamingNamespaceAndAttributeConventions()
    {
        var violations = new List<string>();

        foreach (var controller in GetControllers())
        {
            if (!controller.Name.EndsWith("Controller", StringComparison.Ordinal))
            {
                violations.Add($"{controller.FullName}: name must end with 'Controller'");
            }

            if (controller.Namespace is null
                || !controller.Namespace.StartsWith($"{Assemblies.ApiNamespace}.Controllers.V1.", StringComparison.Ordinal))
            {
                violations.Add($"{controller.FullName}: namespace must start with '{Assemblies.ApiNamespace}.Controllers.V1.'");
            }

            if (controller.GetCustomAttribute<ApiControllerAttribute>(inherit: true) is null)
            {
                violations.Add($"{controller.FullName}: missing [ApiController]");
            }

            if (controller.GetCustomAttribute<ApiVersionAttribute>(inherit: true) is null)
            {
                violations.Add($"{controller.FullName}: missing [ApiVersion]");
            }
        }

        Assert.True(violations.Count == 0, $"Controller convention violations: {string.Join("; ", violations)}");
    }

    [Fact]
    public void EveryControllerActionHasExplicitAuthorization()
    {
        var unprotected = new List<string>();

        foreach (var controller in GetControllers())
        {
            var classHasAuthorize = controller.GetCustomAttributes<AuthorizeAttribute>(inherit: true).Any();

            var actions = controller.GetMethods(BindingFlags.Instance | BindingFlags.Public | BindingFlags.DeclaredOnly)
                .Where(m => !m.IsSpecialName && m.GetCustomAttribute<NonActionAttribute>(inherit: true) is null);

            foreach (var action in actions)
            {
                var methodHasAuthorize = action.GetCustomAttributes<AuthorizeAttribute>(inherit: true).Any();
                var methodHasAllowAnonymous = action.GetCustomAttribute<AllowAnonymousAttribute>(inherit: true) is not null;

                if (!classHasAuthorize && !methodHasAuthorize && !methodHasAllowAnonymous)
                {
                    unprotected.Add($"{controller.Name}.{action.Name}");
                }
            }
        }

        Assert.True(
            unprotected.Count == 0,
            $"Unprotected controller actions: {string.Join(", ", unprotected)}");
    }

    [Fact]
    public void ControllerActionsDoNotExposeDomainTypes()
    {
        var violations = new List<string>();

        foreach (var controller in GetControllers())
        {
            var actions = controller.GetMethods(BindingFlags.Instance | BindingFlags.Public | BindingFlags.DeclaredOnly)
                .Where(m => !m.IsSpecialName && m.GetCustomAttribute<NonActionAttribute>(inherit: true) is null);

            foreach (var action in actions)
            {
                if (ReferencesDomainType(action.ReturnType))
                {
                    violations.Add($"{controller.Name}.{action.Name} return type ({action.ReturnType.Name})");
                }

                foreach (var param in action.GetParameters())
                {
                    if (ReferencesDomainType(param.ParameterType))
                    {
                        violations.Add($"{controller.Name}.{action.Name} parameter '{param.Name}' ({param.ParameterType.Name})");
                    }
                }
            }
        }

        Assert.True(
            violations.Count == 0,
            $"Controller actions exposing Domain types: {string.Join("; ", violations)}");
    }

    [Fact]
    public void ControllersDoNotDependOnDbContextOrInfrastructure()
    {
        var violations = new List<string>();

        foreach (var controller in GetControllers())
        {
            foreach (var ctor in controller.GetConstructors(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic))
            {
                foreach (var param in ctor.GetParameters())
                {
                    if (IsForbiddenControllerDependency(param.ParameterType))
                    {
                        violations.Add($"{controller.Name} ctor param '{param.Name}' ({param.ParameterType.FullName})");
                    }
                }
            }

            foreach (var field in controller.GetFields(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly))
            {
                if (IsForbiddenControllerDependency(field.FieldType))
                {
                    violations.Add($"{controller.Name} field '{field.Name}' ({field.FieldType.FullName})");
                }
            }
        }

        Assert.True(
            violations.Count == 0,
            $"Controller dependency violations: {string.Join("; ", violations)}");
    }

    private static bool IsForbiddenControllerDependency(Type type)
    {
        var ns = type.Namespace ?? string.Empty;
        if (ns.StartsWith(Assemblies.EfCoreNamespace, StringComparison.Ordinal)
            || ns.StartsWith(Assemblies.InfrastructureNamespace, StringComparison.Ordinal))
        {
            return true;
        }

        for (var current = type.BaseType; current is not null; current = current.BaseType)
        {
            if (current.FullName == "Microsoft.EntityFrameworkCore.DbContext")
            {
                return true;
            }
        }

        return false;
    }

    private static bool ReferencesDomainType(Type type)
    {
        if (type == typeof(string) || type.IsPrimitive || type == typeof(void))
        {
            return false;
        }

        if (type.IsArray)
        {
            return ReferencesDomainType(type.GetElementType()!);
        }

        var ns = type.Namespace ?? string.Empty;
        if (ns.StartsWith(Assemblies.DomainNamespace, StringComparison.Ordinal)
            || typeof(AuditedEntity).IsAssignableFrom(type)
            || typeof(TimestampedEntity).IsAssignableFrom(type))
        {
            return true;
        }

        if (type.IsGenericType)
        {
            foreach (var arg in type.GetGenericArguments())
            {
                if (ReferencesDomainType(arg))
                {
                    return true;
                }
            }
        }

        return false;
    }
}
