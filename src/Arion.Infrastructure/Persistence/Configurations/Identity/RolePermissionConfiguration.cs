using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class RolePermissionConfiguration : AuditedEntityConfiguration<RolePermission>
{
    protected override void ConfigureEntity(EntityTypeBuilder<RolePermission> builder)
    {
        builder.ToTable("RolePermission", "dbo");
    }
}
