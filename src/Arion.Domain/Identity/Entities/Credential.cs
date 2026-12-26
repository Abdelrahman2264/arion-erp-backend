using Arion.SharedKernel.Entities;

namespace Arion.Domain.Identity.Entities;

public sealed class Credential : TimestampedEntity
{
    public long UserAccountId { get; private set; }
    public string PasswordHash { get; private set; } = null!;
    public string HashAlgorithm { get; private set; } = null!;
    public bool IsCurrent { get; private set; }
    public DateTime ChangedAt { get; private set; }
    public DateTime? ExpiresAt { get; private set; }

    private Credential() { }

    public static Credential Create(
        long userAccountId,
        string passwordHash,
        string hashAlgorithm,
        DateTime utcNow,
        DateTime? expiresAt)
    {
        return new Credential
        {
            UserAccountId = userAccountId,
            PasswordHash = passwordHash,
            HashAlgorithm = hashAlgorithm,
            IsCurrent = true,
            ChangedAt = utcNow,
            ExpiresAt = expiresAt
        };
    }

    public void Retire() => IsCurrent = false;

    public bool IsExpired(DateTime utcNow) => ExpiresAt.HasValue && ExpiresAt.Value <= utcNow;
}
