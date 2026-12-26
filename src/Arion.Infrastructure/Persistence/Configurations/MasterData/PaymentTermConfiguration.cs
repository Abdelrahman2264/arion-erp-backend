using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class PaymentTermConfiguration : AuditedEntityConfiguration<PaymentTerm>
{
    protected override void ConfigureEntity(EntityTypeBuilder<PaymentTerm> builder)
    {
        builder.ToTable("PaymentTerm", "dbo");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.TermType).HasConversion<string>().IsRequired().HasMaxLength(10);
    }
}
