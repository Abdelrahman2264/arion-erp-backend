using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class ActivationToken : TimestampedEntity
{
    public long UserAccountId { get; private set; }
    public string TokenHash { get; private set; } = null!;
    public ActivationPurpose Purpose { get; private set; }
    public DateTime ExpiresAt { get; private set; }
    public DateTime? UsedAt { get; private set; }

    private ActivationToken() { }

    public static ActivationToken Create(
        long userAccountId,
        string tokenHash,
        ActivationPurpose purpose,
        DateTime expiresAt)
    {
        return new ActivationToken
        {
            UserAccountId = userAccountId,
            TokenHash = tokenHash,
            Purpose = purpose,
            ExpiresAt = expiresAt
        };
    }

    public void MarkUsed(DateTime utcNow) => UsedAt = utcNow;

    public bool IsUsable(DateTime utcNow) => !UsedAt.HasValue && ExpiresAt > utcNow;
}
