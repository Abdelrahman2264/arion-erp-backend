using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class BusinessLimitConfiguration : AuditedEntityConfiguration<BusinessLimit>
{
    protected override void ConfigureEntity(EntityTypeBuilder<BusinessLimit> builder)
    {
        builder.ToTable("BusinessLimit", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(60);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(150);
        builder.Property(e => e.ValueType).HasConversion<string>().IsRequired().HasMaxLength(10);
        builder.Property(e => e.NumericValue).HasPrecision(18, 4);
        builder.Property(e => e.TextValue).HasMaxLength(200);
        builder.Property(e => e.EffectiveFrom).HasColumnType("date");
        builder.Property(e => e.EffectiveTo).HasColumnType("date");
    }
}
