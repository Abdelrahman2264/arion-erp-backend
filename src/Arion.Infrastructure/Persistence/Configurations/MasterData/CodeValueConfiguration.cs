using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class CodeValueConfiguration : AuditedEntityConfiguration<CodeValue>
{
    protected override void ConfigureEntity(EntityTypeBuilder<CodeValue> builder)
    {
        builder.ToTable("CodeValue", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(50);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(150);
    }
}
