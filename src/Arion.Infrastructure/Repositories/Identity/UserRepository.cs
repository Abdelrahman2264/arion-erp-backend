using Arion.Application.Identity.Users;
using Arion.Domain.Identity.Entities;
using Arion.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Arion.Infrastructure.Repositories.Identity;

public sealed class UserRepository(ArionDbContext db) : IUserRepository
{
    public Task<UserAccount?> GetByEmailAsync(string email, CancellationToken ct = default) =>
        db.UserAccounts.FirstOrDefaultAsync(u => u.Email == email, ct);

    public Task<UserAccount?> GetByIdAsync(long id, CancellationToken ct = default) =>
        db.UserAccounts.FirstOrDefaultAsync(u => u.Id == id, ct);
}
