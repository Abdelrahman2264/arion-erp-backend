using Arion.Domain.Identity.Entities;
using Shouldly;

namespace Arion.UnitTests.Domain.Identity;

public sealed class RefreshTokenTests
{
    [Fact]
    public void IsUsableReturnsFalseAfterMarkUsed()
    {
        var now = new DateTime(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);
        var token = RefreshToken.Issue(1, "hash", now, now.AddDays(7));

        token.IsUsable(now.AddHours(1)).ShouldBeTrue();
        token.MarkUsed(now.AddHours(1), 2);

        token.IsReused.ShouldBeTrue();
        token.IsUsable(now.AddHours(2)).ShouldBeFalse();
    }

    [Fact]
    public void IsUsableReturnsFalseAfterRevoke()
    {
        var now = new DateTime(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);
        var token = RefreshToken.Issue(1, "hash", now, now.AddDays(7));

        token.Revoke(now.AddHours(1));
        token.IsUsable(now.AddHours(2)).ShouldBeFalse();
    }

    [Fact]
    public void IsUsableReturnsFalseAfterExpiry()
    {
        var now = new DateTime(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);
        var token = RefreshToken.Issue(1, "hash", now, now.AddDays(7));

        token.IsUsable(now.AddDays(7)).ShouldBeFalse();
        token.IsUsable(now.AddDays(8)).ShouldBeFalse();
    }
}
