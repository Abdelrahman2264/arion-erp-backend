using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class RefreshTokenConfiguration : TimestampedEntityConfiguration<RefreshToken>
{
    protected override void ConfigureEntity(EntityTypeBuilder<RefreshToken> builder)
    {
        builder.ToTable("RefreshToken", "dbo");

        builder.Property(e => e.TokenHash).IsRequired().HasMaxLength(64).IsFixedLength().IsUnicode(false);
        builder.Property(e => e.IssuedAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.ExpiresAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.UsedAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.RevokedAt).HasColumnType("datetime2(3)");
    }
}
