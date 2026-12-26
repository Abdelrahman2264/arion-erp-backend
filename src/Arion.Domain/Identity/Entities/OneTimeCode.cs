using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class OneTimeCode : TimestampedEntity
{
    public long UserAccountId { get; private set; }
    public string CodeHash { get; private set; } = null!;
    public OneTimeCodePurpose Purpose { get; private set; }
    public OneTimeCodeChannel Channel { get; private set; }
    public DateTime ExpiresAt { get; private set; }
    public int AttemptCount { get; private set; }
    public DateTime? ConsumedAt { get; private set; }
    public string? RequestedFromIp { get; private set; }

    private OneTimeCode() { }

    public static OneTimeCode CreateLoginCode(
        long userAccountId,
        string codeHash,
        DateTime expiresAt,
        string? requestedFromIp)
    {
        return new OneTimeCode
        {
            UserAccountId = userAccountId,
            CodeHash = codeHash,
            Purpose = OneTimeCodePurpose.Login,
            Channel = OneTimeCodeChannel.Email,
            ExpiresAt = expiresAt,
            AttemptCount = 0,
            RequestedFromIp = requestedFromIp
        };
    }

    public void RegisterFailedAttempt() => AttemptCount++;

    public void Consume(DateTime utcNow) => ConsumedAt = utcNow;

    public bool IsUsable(DateTime utcNow, int maxAttempts) =>
        !ConsumedAt.HasValue && ExpiresAt > utcNow && AttemptCount < maxAttempts;
}
