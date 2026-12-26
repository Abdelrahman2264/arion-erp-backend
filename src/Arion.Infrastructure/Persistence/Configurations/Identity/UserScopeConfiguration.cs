using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class UserScopeConfiguration : AuditedEntityConfiguration<UserScope>
{
    protected override void ConfigureEntity(EntityTypeBuilder<UserScope> builder)
    {
        builder.ToTable("UserScope", "dbo");

        builder.Property(e => e.ScopeMode).HasConversion<string>().IsRequired().HasMaxLength(15);
    }
}
