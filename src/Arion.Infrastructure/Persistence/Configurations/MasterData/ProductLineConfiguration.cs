using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class ProductLineConfiguration : AuditedEntityConfiguration<ProductLine>
{
    protected override void ConfigureEntity(EntityTypeBuilder<ProductLine> builder)
    {
        builder.ToTable("ProductLine", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.SerialPrefix).IsRequired().HasMaxLength(6);
    }
}
