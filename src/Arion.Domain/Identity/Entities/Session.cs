using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class Session : TimestampedEntity
{
    public long UserAccountId { get; private set; }
    public SessionPlatform Platform { get; private set; }
    public string? DeviceInfo { get; private set; }
    public string? IpAddress { get; private set; }
    public DateTime StartedAt { get; private set; }
    public DateTime LastActivityAt { get; private set; }
    public DateTime ExpiresAt { get; private set; }
    public DateTime? RevokedAt { get; private set; }
    public string? RevokedReason { get; private set; }
    public long? RevokedById { get; private set; }

    private Session() { }

    public static Session Start(
        long userAccountId,
        SessionPlatform platform,
        string? deviceInfo,
        string? ipAddress,
        DateTime utcNow,
        DateTime expiresAt)
    {
        return new Session
        {
            UserAccountId = userAccountId,
            Platform = platform,
            DeviceInfo = deviceInfo,
            IpAddress = ipAddress,
            StartedAt = utcNow,
            LastActivityAt = utcNow,
            ExpiresAt = expiresAt
        };
    }

    public void Touch(DateTime utcNow) => LastActivityAt = utcNow;

    public void Revoke(string reason, DateTime utcNow, long? revokedById = null)
    {
        if (RevokedAt.HasValue)
        {
            return;
        }

        RevokedAt = utcNow;
        RevokedReason = reason;
        RevokedById = revokedById;
    }

    public bool IsActive(DateTime utcNow, TimeSpan inactivityTimeout) =>
        !RevokedAt.HasValue && ExpiresAt > utcNow && LastActivityAt.Add(inactivityTimeout) > utcNow;
}
