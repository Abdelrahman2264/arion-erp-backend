using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class WithholdingTaxCodeConfiguration : AuditedEntityConfiguration<WithholdingTaxCode>
{
    protected override void ConfigureEntity(EntityTypeBuilder<WithholdingTaxCode> builder)
    {
        builder.ToTable("WithholdingTaxCode", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.RatePercent).HasPrecision(9, 4);
        builder.Property(e => e.AppliesTo).HasConversion<string>().IsRequired().HasMaxLength(10);
    }
}
