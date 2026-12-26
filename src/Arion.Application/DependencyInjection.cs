using Arion.Application.Identity.Auth;
using FluentValidation;
using Microsoft.Extensions.DependencyInjection;

namespace Arion.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddValidatorsFromAssembly(typeof(DependencyInjection).Assembly, includeInternalTypes: true);
        services.AddIdentityApplication();
        return services;
    }

    private static IServiceCollection AddIdentityApplication(this IServiceCollection services)
    {
        services.AddScoped<IAuthService, AuthService>();
        return services;
    }
}
