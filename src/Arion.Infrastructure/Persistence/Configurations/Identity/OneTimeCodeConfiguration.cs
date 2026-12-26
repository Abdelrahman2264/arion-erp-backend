using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class OneTimeCodeConfiguration : TimestampedEntityConfiguration<OneTimeCode>
{
    protected override void ConfigureEntity(EntityTypeBuilder<OneTimeCode> builder)
    {
        builder.ToTable("OneTimeCode", "dbo");

        builder.Property(e => e.CodeHash).IsRequired().HasMaxLength(200);
        builder.Property(e => e.Purpose).HasConversion<string>().IsRequired().HasMaxLength(20);
        builder.Property(e => e.Channel).HasConversion<string>().IsRequired().HasMaxLength(10);
        builder.Property(e => e.ExpiresAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.ConsumedAt).HasColumnType("datetime2(3)");
        builder.Property(e => e.RequestedFromIp).HasMaxLength(45);
    }
}
