namespace Arion.Domain.Identity.Entities;

public static class SessionRevokeReasons
{
    public const string Logout = "Logout";
    public const string TokenReuse = "TokenReuse";
    public const string Deactivated = "Deactivated";
    public const string PasswordChanged = "PasswordChanged";
    public const string Expired = "Expired";
}
