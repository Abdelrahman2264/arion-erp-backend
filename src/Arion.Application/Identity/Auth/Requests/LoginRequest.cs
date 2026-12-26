namespace Arion.Application.Identity.Auth.Requests;

public sealed record LoginRequest(string Email, string Password, string Platform);
