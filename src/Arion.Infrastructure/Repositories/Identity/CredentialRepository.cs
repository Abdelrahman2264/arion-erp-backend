using Arion.Application.Identity.Auth;
using Arion.Domain.Identity.Entities;
using Arion.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Arion.Infrastructure.Repositories.Identity;

public sealed class CredentialRepository(ArionDbContext db) : ICredentialRepository
{
    public Task<Credential?> GetCurrentAsync(long userId, CancellationToken ct = default) =>
        db.Credentials.FirstOrDefaultAsync(c => c.UserAccountId == userId && c.IsCurrent, ct);
}
