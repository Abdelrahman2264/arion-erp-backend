using Arion.Domain.Identity.Entities;
using Shouldly;

namespace Arion.UnitTests.Domain.Identity;

public sealed class UserAccountTests
{
    [Fact]
    public void FailedLoginsReachLimitAndLockAccount()
    {
        var now = new DateTime(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);
        var user = UserAccount.CreateForEmployee("jdoe", "jdoe@arion.test", "John Doe", 10);

        user.RegisterFailedLogin(3, TimeSpan.FromMinutes(15), now);
        user.RegisterFailedLogin(3, TimeSpan.FromMinutes(15), now);
        user.IsCurrentlyLocked(now).ShouldBeFalse();
        user.FailedLoginCount.ShouldBe(2);

        user.RegisterFailedLogin(3, TimeSpan.FromMinutes(15), now);
        user.IsLocked.ShouldBeTrue();
        user.IsCurrentlyLocked(now).ShouldBeTrue();
        user.LockedUntil.ShouldBe(now.AddMinutes(15));
    }

    [Fact]
    public void SuccessfulLoginResetsCounterAndUnlocksAccount()
    {
        var now = new DateTime(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);
        var user = UserAccount.CreateForEmployee("jdoe", "jdoe@arion.test", "John Doe", 10);
        user.RegisterFailedLogin(1, TimeSpan.FromMinutes(15), now);

        var later = now.AddMinutes(20);
        user.RegisterSuccessfulLogin(later);

        user.FailedLoginCount.ShouldBe(0);
        user.IsLocked.ShouldBeFalse();
        user.LockedUntil.ShouldBeNull();
        user.LastLoginAt.ShouldBe(later);
    }

    [Fact]
    public void IsCurrentlyLockedReturnsFalseAfterLockedUntilPasses()
    {
        var now = new DateTime(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);
        var user = UserAccount.CreateForEmployee("jdoe", "jdoe@arion.test", "John Doe", 10);

        user.RegisterFailedLogin(1, TimeSpan.FromMinutes(15), now);

        user.IsCurrentlyLocked(now.AddMinutes(14)).ShouldBeTrue();
        user.IsCurrentlyLocked(now.AddMinutes(15)).ShouldBeFalse();
        user.IsCurrentlyLocked(now.AddMinutes(30)).ShouldBeFalse();
    }
}
