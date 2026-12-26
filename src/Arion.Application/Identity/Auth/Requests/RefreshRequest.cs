namespace Arion.Application.Identity.Auth.Requests;

public sealed record RefreshRequest(string RefreshToken, long? FactoryId);
