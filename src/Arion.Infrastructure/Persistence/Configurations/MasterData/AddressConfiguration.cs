using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class AddressConfiguration : AuditedEntityConfiguration<Address>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Address> builder)
    {
        builder.ToTable("Address", "dbo");

        builder.Property(e => e.Line1).IsRequired().HasMaxLength(200);
        builder.Property(e => e.Line2).HasMaxLength(200);
        builder.Property(e => e.PostalCode).HasMaxLength(20);
        builder.Property(e => e.Notes).HasMaxLength(300);
    }
}
