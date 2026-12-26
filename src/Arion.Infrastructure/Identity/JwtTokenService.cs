using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using Arion.Application.Common.Security;
using Arion.Application.Identity.Auth;
using Arion.SharedKernel.Abstractions;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace Arion.Infrastructure.Identity;

public sealed class JwtTokenService(JwtSettings settings, IClock clock) : ITokenService
{
    private static readonly JsonWebTokenHandler TokenHandler = new();

    public AccessToken CreateAccessToken(AccessTokenData data)
    {
        var now = clock.UtcNow;
        var expiresAt = now.AddMinutes(settings.AccessTokenMinutes);

        var claims = new Dictionary<string, object>
        {
            [AppClaims.UserId] = data.UserId.ToString(CultureInfo.InvariantCulture),
            [AppClaims.SessionId] = data.SessionId.ToString(CultureInfo.InvariantCulture),
            [AppClaims.Platform] = data.Platform
        };

        if (data.FactoryId.HasValue)
        {
            claims[AppClaims.FactoryId] = data.FactoryId.Value.ToString(CultureInfo.InvariantCulture);
        }

        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(settings.Key));
        var descriptor = new SecurityTokenDescriptor
        {
            Issuer = settings.Issuer,
            Audience = settings.Audience,
            Claims = claims,
            NotBefore = now,
            IssuedAt = now,
            Expires = expiresAt,
            SigningCredentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256)
        };

        var token = TokenHandler.CreateToken(descriptor);
        return new AccessToken(token, expiresAt);
    }

    public GeneratedRefreshToken CreateRefreshToken()
    {
        var bytes = RandomNumberGenerator.GetBytes(64);
        var rawToken = Base64UrlEncoder.Encode(bytes);
        var tokenHash = HashToken(rawToken);
        return new GeneratedRefreshToken(rawToken, tokenHash);
    }

    public string HashToken(string rawToken)
    {
        var hashBytes = SHA256.HashData(Encoding.UTF8.GetBytes(rawToken));
        return Convert.ToHexStringLower(hashBytes);
    }
}
