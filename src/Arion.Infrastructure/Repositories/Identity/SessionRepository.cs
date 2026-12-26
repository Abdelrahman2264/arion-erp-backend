using Arion.Application.Identity.Auth;
using Arion.Domain.Identity.Entities;
using Arion.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Arion.Infrastructure.Repositories.Identity;

public sealed class SessionRepository(ArionDbContext db) : ISessionRepository
{
    public void Add(Session session) => db.Sessions.Add(session);

    public Task<Session?> GetByIdAsync(long id, CancellationToken ct = default) =>
        db.Sessions.FirstOrDefaultAsync(s => s.Id == id, ct);
}
