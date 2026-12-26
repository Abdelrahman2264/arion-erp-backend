namespace Arion.Application.Identity.Auth;

public sealed record AccessTokenData(long UserId, long SessionId, long? FactoryId, string Platform);

public sealed record AccessToken(string Token, DateTime ExpiresAt);

public sealed record GeneratedRefreshToken(string RawToken, string TokenHash);

public interface ITokenService
{
    AccessToken CreateAccessToken(AccessTokenData data);
    GeneratedRefreshToken CreateRefreshToken();
    string HashToken(string rawToken);
}
