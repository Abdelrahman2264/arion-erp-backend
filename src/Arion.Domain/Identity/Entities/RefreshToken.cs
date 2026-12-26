using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class RefreshToken : TimestampedEntity
{
    public long SessionId { get; private set; }
    public string TokenHash { get; private set; } = null!;
    public DateTime IssuedAt { get; private set; }
    public DateTime ExpiresAt { get; private set; }
    public DateTime? UsedAt { get; private set; }
    public DateTime? RevokedAt { get; private set; }
    public long? ReplacedByTokenId { get; private set; }

    private RefreshToken() { }

    public static RefreshToken Issue(long sessionId, string tokenHash, DateTime utcNow, DateTime expiresAt)
    {
        return new RefreshToken
        {
            SessionId = sessionId,
            TokenHash = tokenHash,
            IssuedAt = utcNow,
            ExpiresAt = expiresAt
        };
    }

    public void MarkUsed(DateTime utcNow, long? replacedByTokenId = null)
    {
        UsedAt = utcNow;
        ReplacedByTokenId = replacedByTokenId;
    }

    public void Revoke(DateTime utcNow) => RevokedAt = utcNow;

    public bool IsReused => UsedAt != null;

    public bool IsUsable(DateTime utcNow) => !UsedAt.HasValue && !RevokedAt.HasValue && ExpiresAt > utcNow;
}
