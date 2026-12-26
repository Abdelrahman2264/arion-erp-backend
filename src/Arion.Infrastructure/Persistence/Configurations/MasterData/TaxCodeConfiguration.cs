using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class TaxCodeConfiguration : AuditedEntityConfiguration<TaxCode>
{
    protected override void ConfigureEntity(EntityTypeBuilder<TaxCode> builder)
    {
        builder.ToTable("TaxCode", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.TaxType).HasConversion<string>().IsRequired().HasMaxLength(10);
    }
}
