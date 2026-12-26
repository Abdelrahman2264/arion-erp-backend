using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class ExchangeRateConfiguration : AuditedEntityConfiguration<ExchangeRate>
{
    protected override void ConfigureEntity(EntityTypeBuilder<ExchangeRate> builder)
    {
        builder.ToTable("ExchangeRate", "dbo");

        builder.Property(e => e.RateDate).HasColumnType("date");
        builder.Property(e => e.RateToBase).HasPrecision(18, 8);
    }
}
