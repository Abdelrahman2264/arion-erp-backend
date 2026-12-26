using Arion.Domain.Identity.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.Identity;

public sealed class UserFactoryAccessConfiguration : AuditedEntityConfiguration<UserFactoryAccess>
{
    protected override void ConfigureEntity(EntityTypeBuilder<UserFactoryAccess> builder)
    {
        builder.ToTable("UserFactoryAccess", "dbo");
    }
}
