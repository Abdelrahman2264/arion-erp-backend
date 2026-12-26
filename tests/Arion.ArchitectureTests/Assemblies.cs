using System.Reflection;

namespace Arion.ArchitectureTests;

internal static class Assemblies
{
    public const string SharedKernelNamespace = "Arion.SharedKernel";
    public const string DomainNamespace = "Arion.Domain";
    public const string ApplicationNamespace = "Arion.Application";
    public const string InfrastructureNamespace = "Arion.Infrastructure";
    public const string ApiNamespace = "Arion.Api";
    public const string EfCoreNamespace = "Microsoft.EntityFrameworkCore";

    public static Assembly SharedKernel { get; } = typeof(Arion.SharedKernel.Results.Result).Assembly;
    public static Assembly Domain { get; } = typeof(Arion.Domain.Identity.Entities.UserAccount).Assembly;
    public static Assembly Application { get; } = typeof(Arion.Application.DependencyInjection).Assembly;
    public static Assembly Infrastructure { get; } = typeof(Arion.Infrastructure.DependencyInjection).Assembly;
    public static Assembly Api { get; } = typeof(Program).Assembly;
}
