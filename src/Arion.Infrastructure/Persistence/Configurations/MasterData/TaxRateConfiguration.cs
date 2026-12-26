using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class TaxRateConfiguration : AuditedEntityConfiguration<TaxRate>
{
    protected override void ConfigureEntity(EntityTypeBuilder<TaxRate> builder)
    {
        builder.ToTable("TaxRate", "dbo");

        builder.Property(e => e.RatePercent).HasPrecision(9, 4);
        builder.Property(e => e.EffectiveFrom).HasColumnType("date");
        builder.Property(e => e.EffectiveTo).HasColumnType("date");
    }
}
