using Arion.Domain.Identity.Entities;

namespace Arion.Application.Identity.Auth;

public interface ISessionRepository
{
    void Add(Session session);
    Task<Session?> GetByIdAsync(long id, CancellationToken ct = default);
}
