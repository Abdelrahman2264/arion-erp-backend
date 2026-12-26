using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class AppModuleConfiguration : AuditedEntityConfiguration<AppModule>
{
    protected override void ConfigureEntity(EntityTypeBuilder<AppModule> builder)
    {
        builder.ToTable("AppModule", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Description).HasMaxLength(300);
    }
}
