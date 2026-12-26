using System.Security.Claims;
using Arion.Application.Common.Security;
using Arion.SharedKernel.Abstractions;

namespace Arion.Api.Services;

public sealed class CurrentUser(IHttpContextAccessor httpContextAccessor) : ICurrentUser
{
    private ClaimsPrincipal? Principal => httpContextAccessor.HttpContext?.User;

    public bool IsAuthenticated => Principal?.Identity?.IsAuthenticated ?? false;

    public long UserId => TryGetLongClaim(AppClaims.UserId) ?? 0;

    public long? SessionId => TryGetLongClaim(AppClaims.SessionId);

    public long? FactoryId => TryGetLongClaim(AppClaims.FactoryId);

    public string? Platform => Principal?.FindFirstValue(AppClaims.Platform);

    public string? IpAddress => httpContextAccessor.HttpContext?.Connection.RemoteIpAddress?.ToString();

    private long? TryGetLongClaim(string claimType)
    {
        var value = Principal?.FindFirstValue(claimType);
        return long.TryParse(value, out var parsed) ? parsed : null;
    }
}
