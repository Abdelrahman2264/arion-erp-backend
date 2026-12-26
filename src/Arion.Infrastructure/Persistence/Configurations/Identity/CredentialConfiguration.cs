using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class CredentialConfiguration : TimestampedEntityConfiguration<Credential>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Credential> builder)
    {
        builder.ToTable("Credential", "dbo");

        builder.Property(e => e.PasswordHash).IsRequired().HasMaxLength(500);
        builder.Property(e => e.HashAlgorithm).IsRequired().HasMaxLength(30);
        builder.Property(e => e.ChangedAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.ExpiresAt).HasColumnType("datetime2(3)");
    }
}
