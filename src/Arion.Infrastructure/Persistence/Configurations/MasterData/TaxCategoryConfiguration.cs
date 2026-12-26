using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class TaxCategoryConfiguration : AuditedEntityConfiguration<TaxCategory>
{
    protected override void ConfigureEntity(EntityTypeBuilder<TaxCategory> builder)
    {
        builder.ToTable("TaxCategory", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(60);
    }
}
