using System.Security.Claims;
using Arion.Application.Common.Security;
using Microsoft.AspNetCore.Authorization;

namespace Arion.Api.Authorization;

public sealed class PermissionAuthorizationHandler(IServiceProvider serviceProvider)
    : AuthorizationHandler<PermissionRequirement>
{
    protected override async Task HandleRequirementAsync(
        AuthorizationHandlerContext context,
        PermissionRequirement requirement)
    {
        var userIdRaw = context.User.FindFirstValue(AppClaims.UserId);
        if (!long.TryParse(userIdRaw, out var userId) || userId <= 0)
        {
            return;
        }

        var factoryIdRaw = context.User.FindFirstValue(AppClaims.FactoryId);
        long? factoryId = long.TryParse(factoryIdRaw, out var parsedFactoryId) ? parsedFactoryId : null;

        var platform = context.User.FindFirstValue(AppClaims.Platform) ?? string.Empty;

        var cancellationToken = context.Resource is HttpContext httpContext
            ? httpContext.RequestAborted
            : CancellationToken.None;

        // Resolved lazily so the host can start before the Auth module registers IPermissionService.
        var permissionService = serviceProvider.GetRequiredService<IPermissionService>();
        var codes = await permissionService.GetPermissionCodesAsync(userId, factoryId, platform, cancellationToken);
        if (codes.Contains(requirement.PermissionCode))
        {
            context.Succeed(requirement);
        }
    }
}
