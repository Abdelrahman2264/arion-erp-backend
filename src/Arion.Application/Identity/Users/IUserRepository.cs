using Arion.Domain.Identity.Entities;

namespace Arion.Application.Identity.Users;

public interface IUserRepository
{
    Task<UserAccount?> GetByEmailAsync(string email, CancellationToken ct = default);
    Task<UserAccount?> GetByIdAsync(long id, CancellationToken ct = default);
}
