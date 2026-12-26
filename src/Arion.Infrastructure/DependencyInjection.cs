using Arion.Application.Common.Interfaces;
using Arion.Application.Common.Security;
using Arion.Application.Identity.Auth;
using Arion.Application.Identity.Users;
using Arion.Infrastructure.Common;
using Arion.Infrastructure.Identity;
using Arion.Infrastructure.Persistence;
using Arion.Infrastructure.Persistence.Interceptors;
using Arion.Infrastructure.Repositories.Identity;
using Arion.SharedKernel.Abstractions;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace Arion.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services,
        string connectionString,
        JwtSettings jwt)
    {
        services.AddSingleton(jwt);
        services.AddSingleton<IClock, SystemClock>();
        services.AddMemoryCache();
        services.AddSingleton<PermissionCacheState>();

        services.AddScoped<SoftDeleteInterceptor>();
        services.AddScoped<AuditSaveChangesInterceptor>();

        services.AddDbContext<ArionDbContext>((sp, options) =>
            options.UseSqlServer(connectionString)
                .AddInterceptors(
                    sp.GetRequiredService<SoftDeleteInterceptor>(),
                    sp.GetRequiredService<AuditSaveChangesInterceptor>()));

        services.AddScoped<IUnitOfWork, UnitOfWork>();

        services.AddSingleton<IPasswordHasher, PasswordHasher>();
        services.AddSingleton<ITokenService, JwtTokenService>();
        services.AddScoped<IAccessResolver, AccessResolver>();
        services.AddScoped<IPermissionService, PermissionService>();
        services.AddScoped<IPermissionSyncService, PermissionSyncService>();

        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<ICredentialRepository, CredentialRepository>();
        services.AddScoped<ISessionRepository, SessionRepository>();
        services.AddScoped<IRefreshTokenRepository, RefreshTokenRepository>();

        return services;
    }
}
