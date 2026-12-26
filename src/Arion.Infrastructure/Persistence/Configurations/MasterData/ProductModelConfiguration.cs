using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class ProductModelConfiguration : AuditedEntityConfiguration<ProductModel>
{
    protected override void ConfigureEntity(EntityTypeBuilder<ProductModel> builder)
    {
        builder.ToTable("ProductModel", "dbo");

        builder.Property(e => e.SizeDescription).HasMaxLength(100);
    }
}
