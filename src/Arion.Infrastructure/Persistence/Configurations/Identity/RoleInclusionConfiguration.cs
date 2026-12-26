using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class RoleInclusionConfiguration : AuditedEntityConfiguration<RoleInclusion>
{
    protected override void ConfigureEntity(EntityTypeBuilder<RoleInclusion> builder)
    {
        builder.ToTable("RoleInclusion", "dbo");
    }
}
