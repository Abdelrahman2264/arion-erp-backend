using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class TaxStatusConfiguration : AuditedEntityConfiguration<TaxStatus>
{
    protected override void ConfigureEntity(EntityTypeBuilder<TaxStatus> builder)
    {
        builder.ToTable("TaxStatus", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(60);
        builder.Property(e => e.AppliesTo).HasConversion<string>().IsRequired().HasMaxLength(10);
    }
}
