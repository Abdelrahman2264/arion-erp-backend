using Arion.Domain.Identity.Entities;

namespace Arion.Application.Identity.Auth;

public interface ICredentialRepository
{
    Task<Credential?> GetCurrentAsync(long userId, CancellationToken ct = default);
}
