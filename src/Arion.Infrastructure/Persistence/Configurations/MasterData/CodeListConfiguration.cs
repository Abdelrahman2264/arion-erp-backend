using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class CodeListConfiguration : AuditedEntityConfiguration<CodeList>
{
    protected override void ConfigureEntity(EntityTypeBuilder<CodeList> builder)
    {
        builder.ToTable("CodeList", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(50);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Description).HasMaxLength(300);
    }
}
