using Arion.SharedKernel.Abstractions;
using Arion.SharedKernel.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;

namespace Arion.Infrastructure.Persistence.Interceptors;

public sealed class AuditSaveChangesInterceptor(ICurrentUser currentUser, IClock clock) : SaveChangesInterceptor
{
    public override InterceptionResult<int> SavingChanges(
        DbContextEventData eventData,
        InterceptionResult<int> result)
    {
        ApplyAudit(eventData.Context);
        return base.SavingChanges(eventData, result);
    }

    public override ValueTask<InterceptionResult<int>> SavingChangesAsync(
        DbContextEventData eventData,
        InterceptionResult<int> result,
        CancellationToken cancellationToken = default)
    {
        ApplyAudit(eventData.Context);
        return base.SavingChangesAsync(eventData, result, cancellationToken);
    }

    private void ApplyAudit(DbContext? context)
    {
        if (context is null)
        {
            return;
        }

        var now = clock.UtcNow;
        var actorId = currentUser.IsAuthenticated ? currentUser.UserId : ArionDbContext.SystemUserId;

        foreach (var entry in context.ChangeTracker.Entries())
        {
            if (entry.Entity is AuditedEntity audited)
            {
                if (entry.State == EntityState.Added)
                {
                    audited.CreatedAt = now;
                    audited.CreatedById = actorId;
                }
                else if (entry.State == EntityState.Modified)
                {
                    audited.UpdatedAt = now;
                    audited.UpdatedById = actorId;
                    entry.Property(nameof(AuditedEntity.CreatedAt)).IsModified = false;
                    entry.Property(nameof(AuditedEntity.CreatedById)).IsModified = false;
                }
            }
            else if (entry.Entity is TimestampedEntity timestamped)
            {
                if (entry.State == EntityState.Added)
                {
                    timestamped.CreatedAt = now;
                }
                else if (entry.State == EntityState.Modified)
                {
                    timestamped.UpdatedAt = now;
                }
            }
        }

        // TODO: write AuditLogEntry/AuditChangeDetail rows here once Platform.Audit entities exist.
    }
}
