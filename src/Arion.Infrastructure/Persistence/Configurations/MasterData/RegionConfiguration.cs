using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class RegionConfiguration : AuditedEntityConfiguration<Region>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Region> builder)
    {
        builder.ToTable("Region", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.RegionType).HasConversion<string>().IsRequired().HasMaxLength(15);
    }
}
