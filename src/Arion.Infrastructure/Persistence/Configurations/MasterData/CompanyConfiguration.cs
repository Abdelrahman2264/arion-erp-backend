using Arion.Domain.MasterData.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Arion.Infrastructure.Persistence.Configurations.MasterData;

public sealed class CompanyConfiguration : AuditedEntityConfiguration<Company>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Company> builder)
    {
        builder.ToTable("Company", "dbo");

        builder.Property(e => e.LegalName).IsRequired().HasMaxLength(200);
        builder.Property(e => e.TradeName).HasMaxLength(200);
        builder.Property(e => e.TaxNumber).IsRequired().HasMaxLength(50);
        builder.Property(e => e.CommercialRegisterNo).HasMaxLength(50);
        builder.Property(e => e.Phone).HasMaxLength(30);
        builder.Property(e => e.Email).HasMaxLength(256);
    }
}
