namespace Arion.Application.Identity.Auth;

public sealed class AuthSettings
{
    public const string SectionName = "Auth";

    public int MaxFailedLogins { get; set; } = 5;
    public int LockMinutes { get; set; } = 15;
    public int SessionHours { get; set; } = 12;
    public int InactivityMinutes { get; set; } = 60;
    public int RefreshTokenDays { get; set; } = 7;
}
