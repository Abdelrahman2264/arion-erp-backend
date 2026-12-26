using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class UserAccountConfiguration : AuditedEntityConfiguration<UserAccount>
{
    protected override void ConfigureEntity(EntityTypeBuilder<UserAccount> builder)
    {
        builder.ToTable("UserAccount", "dbo");

        builder.Property(e => e.Username).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Email).IsRequired().HasMaxLength(256);
        builder.Property(e => e.DisplayName).IsRequired().HasMaxLength(150);
        builder.Property(e => e.AccountType).HasConversion<string>().IsRequired().HasMaxLength(10);
        builder.Property(e => e.LockedUntil).HasColumnType("datetime2(3)");
        builder.Property(e => e.LastLoginAt).HasColumnType("datetime2(3)");
    }
}
