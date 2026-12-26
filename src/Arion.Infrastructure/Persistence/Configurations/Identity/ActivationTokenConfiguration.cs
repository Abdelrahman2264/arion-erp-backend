using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class ActivationTokenConfiguration : TimestampedEntityConfiguration<ActivationToken>
{
    protected override void ConfigureEntity(EntityTypeBuilder<ActivationToken> builder)
    {
        builder.ToTable("ActivationToken", "dbo");

        builder.Property(e => e.TokenHash).IsRequired().HasMaxLength(64).IsFixedLength().IsUnicode(false);
        builder.Property(e => e.Purpose).HasConversion<string>().IsRequired().HasMaxLength(15);
        builder.Property(e => e.ExpiresAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.UsedAt).HasColumnType("datetime2(3)");
    }
}
