using Arion.Domain.Identity.Entities;

namespace Arion.Application.Identity.Auth;

public interface IRefreshTokenRepository
{
    void Add(RefreshToken token);
    Task<RefreshToken?> GetByHashAsync(string tokenHash, CancellationToken ct = default);
    Task RevokeAllForSessionAsync(long sessionId, DateTime utcNow, CancellationToken ct = default);
}
