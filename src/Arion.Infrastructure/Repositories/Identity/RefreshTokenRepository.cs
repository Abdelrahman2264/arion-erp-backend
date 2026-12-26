using Arion.Application.Identity.Auth;
using Arion.Domain.Identity.Entities;
using Arion.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Arion.Infrastructure.Repositories.Identity;

public sealed class RefreshTokenRepository(ArionDbContext db) : IRefreshTokenRepository
{
    public void Add(RefreshToken token) => db.RefreshTokens.Add(token);

    public Task<RefreshToken?> GetByHashAsync(string tokenHash, CancellationToken ct = default) =>
        db.RefreshTokens.FirstOrDefaultAsync(t => t.TokenHash == tokenHash, ct);

    public async Task RevokeAllForSessionAsync(long sessionId, DateTime utcNow, CancellationToken ct = default)
    {
        var activeTokens = await db.RefreshTokens
            .Where(t => t.SessionId == sessionId && t.RevokedAt == null)
            .ToListAsync(ct);

        foreach (var token in activeTokens)
        {
            token.Revoke(utcNow);
        }
    }
}
