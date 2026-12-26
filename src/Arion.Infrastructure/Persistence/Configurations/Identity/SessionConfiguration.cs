using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class SessionConfiguration : TimestampedEntityConfiguration<Session>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Session> builder)
    {
        builder.ToTable("Session", "dbo");

        builder.Property(e => e.Platform).HasConversion<string>().IsRequired().HasMaxLength(10);
        builder.Property(e => e.DeviceInfo).HasMaxLength(300);
        builder.Property(e => e.IpAddress).HasMaxLength(45);
        builder.Property(e => e.StartedAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.LastActivityAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.ExpiresAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.RevokedAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.RevokedReason).HasMaxLength(100);
    }
}
