namespace Arion.Application.Identity.Auth.Responses;

public sealed record MeResponse(
    long UserId,
    string DisplayName,
    string Email,
    long SessionId,
    long? FactoryId,
    string Platform,
    IReadOnlyList<string> Permissions);
