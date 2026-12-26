using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class TaxDeterminationRuleConfiguration : AuditedEntityConfiguration<TaxDeterminationRule>
{
    protected override void ConfigureEntity(EntityTypeBuilder<TaxDeterminationRule> builder)
    {
        builder.ToTable("TaxDeterminationRule", "dbo");

        builder.Property(e => e.Direction).HasConversion<string>().IsRequired().HasMaxLength(10);
    }
}
