namespace Arion.SharedKernel.Abstractions;

public interface ICurrentUser
{
    bool IsAuthenticated { get; }
    long UserId { get; }
    long? SessionId { get; }
    long? FactoryId { get; }
    string? Platform { get; }
    string? IpAddress { get; }
}