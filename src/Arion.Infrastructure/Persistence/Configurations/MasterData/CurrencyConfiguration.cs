using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class CurrencyConfiguration : AuditedEntityConfiguration<Currency>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Currency> builder)
    {
        builder.ToTable("Currency", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(3).IsFixedLength().IsUnicode(false);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(60);
        builder.Property(e => e.Symbol).IsRequired().HasMaxLength(5);
    }
}
