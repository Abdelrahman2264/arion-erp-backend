using Arion.Domain.Identity.Entities;
using Arion.Domain.Identity.Enums;
using Shouldly;

namespace Arion.UnitTests.Domain.Identity;

public sealed class SessionTests
{
    [Fact]
    public void IsActiveReturnsFalseWhenRevokedExpiredOrInactive()
    {
        var start = new DateTime(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);
        var timeout = TimeSpan.FromMinutes(60);

        var active = Session.Start(1, SessionPlatform.Web, "agent", "127.0.0.1", start, start.AddHours(12));
        active.IsActive(start.AddMinutes(30), timeout).ShouldBeTrue();
        active.IsActive(start.AddMinutes(60), timeout).ShouldBeFalse();
        active.IsActive(start.AddHours(12), timeout).ShouldBeFalse();

        active.Revoke(SessionRevokeReasons.Logout, start.AddMinutes(10));
        active.IsActive(start.AddMinutes(20), timeout).ShouldBeFalse();
    }

    [Fact]
    public void RevokeTwiceKeepsFirstReason()
    {
        var start = new DateTime(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);
        var session = Session.Start(1, SessionPlatform.Web, "agent", "127.0.0.1", start, start.AddHours(12));

        var firstRevokeTime = start.AddMinutes(5);
        session.Revoke(SessionRevokeReasons.Logout, firstRevokeTime, 42);
        session.Revoke(SessionRevokeReasons.TokenReuse, start.AddMinutes(10), 99);

        session.RevokedReason.ShouldBe(SessionRevokeReasons.Logout);
        session.RevokedAt.ShouldBe(firstRevokeTime);
        session.RevokedById.ShouldBe(42);
    }
}
