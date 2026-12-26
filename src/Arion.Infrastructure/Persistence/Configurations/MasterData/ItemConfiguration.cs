using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class ItemConfiguration : AuditedEntityConfiguration<Item>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Item> builder)
    {
        builder.ToTable("Item", "dbo");

        builder.Property(e => e.ItemCode).IsRequired().HasMaxLength(40);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(200);
        builder.Property(e => e.ItemType).HasConversion<string>().IsRequired().HasMaxLength(15);
        builder.Property(e => e.Description).HasMaxLength(500);
    }
}
