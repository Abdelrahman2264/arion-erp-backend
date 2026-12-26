using Arion.SharedKernel.Security;
using Arion.Api.Authorization;
using Arion.Api.Extensions;
using Arion.Application.Identity.Auth;
using Arion.Application.Identity.Auth.Requests;
using Arion.Application.Identity.Permissions;
using Arion.Domain.Identity.Enums;
using Asp.Versioning;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace Arion.Api.Controllers.V1.Identity;

[ApiController]
[ApiVersion("1.0")]
[Route("api/v{version:apiVersion}/identity/auth")]
public sealed class AuthController(IAuthService authService) : ControllerBase
{
    [HttpPost("login")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceCollectionExtensions.AuthRateLimitPolicy)]
    public async Task<IActionResult> Login([FromBody] LoginRequest request, CancellationToken ct)
    {
        var deviceInfo = Request.Headers.UserAgent.ToString();
        var result = await authService.LoginAsync(request, string.IsNullOrWhiteSpace(deviceInfo) ? null : deviceInfo, ct);
        return this.ToActionResult(result, Ok);
    }

    [HttpPost("refresh")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceCollectionExtensions.AuthRateLimitPolicy)]
    public async Task<IActionResult> Refresh([FromBody] RefreshRequest request, CancellationToken ct)
    {
        var result = await authService.RefreshAsync(request, ct);
        return this.ToActionResult(result, Ok);
    }

    [HttpPost("logout")]
    [Authorize]
    public async Task<IActionResult> Logout(CancellationToken ct)
    {
        var result = await authService.LogoutAsync(ct);
        return this.ToActionResult(result);
    }

    [HttpPost("switch-factory")]
    [Authorize]
    public async Task<IActionResult> SwitchFactory([FromBody] SwitchFactoryRequest request, CancellationToken ct)
    {
        var result = await authService.SwitchFactoryAsync(request, ct);
        return this.ToActionResult(result, Ok);
    }

    [HttpGet("me")]
    [Authorize]
    public async Task<IActionResult> Me(CancellationToken ct)
    {
        var result = await authService.GetMeAsync(ct);
        return this.ToActionResult(result, Ok);
    }

    [HttpGet("permission-check")]
    [HasPermission(
        IdentityPermissions.UsersView,
        Module = "PLATFORM",
        Area = "Users",
        Action = PermissionAction.View,
        Name = "View users",
        Description = "Lists user accounts",
        IsBusinessRecordPermission = false)]
    public IActionResult PermissionCheck() => Ok(new { ok = true });
}

// Comment From Elmasry for testing 