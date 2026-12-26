using Arion.Application.Identity.Auth.Requests;
using Arion.Application.Identity.Auth.Responses;
using Arion.SharedKernel.Results;

namespace Arion.Application.Identity.Auth;

public interface IAuthService
{
    Task<Result<AuthTokensResponse>> LoginAsync(LoginRequest request, string? deviceInfo, CancellationToken ct = default);
    Task<Result<AuthTokensResponse>> RefreshAsync(RefreshRequest request, CancellationToken ct = default);
    Task<Result> LogoutAsync(CancellationToken ct = default);
    Task<Result<AuthTokensResponse>> SwitchFactoryAsync(SwitchFactoryRequest request, CancellationToken ct = default);
    Task<Result<MeResponse>> GetMeAsync(CancellationToken ct = default);
}
