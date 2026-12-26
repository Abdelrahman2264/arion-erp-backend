using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class FactoryConfiguration : AuditedEntityConfiguration<Factory>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Factory> builder)
    {
        builder.ToTable("Factory", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
    }
}
