using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class PermissionConfiguration : AuditedEntityConfiguration<Permission>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Permission> builder)
    {
        builder.ToTable("Permission", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(100);
        builder.Property(e => e.FunctionArea).HasMaxLength(50);
        builder.Property(e => e.Action).HasColumnName("Action").HasConversion<string>().IsRequired().HasMaxLength(10);
        builder.Property(e => e.Description).HasMaxLength(300);
    }
}
