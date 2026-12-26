namespace Arion.Application.Identity.Auth.Responses;

public sealed record AuthTokensResponse(
    string AccessToken,
    DateTime AccessTokenExpiresAt,
    string? RefreshToken,
    DateTime? RefreshTokenExpiresAt,
    long? FactoryId,
    bool MustChangePassword);
