using Arion.Domain.Identity.Entities;
using Arion.Domain.Identity.Enums;
using Arion.Domain.MasterData.Entities;
using Arion.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Arion.IntegrationTests.Persistence;

public sealed class ModelMappingTests
{
    [Fact]
    public async Task IdentityTablesMapCleanlyToDatabase()
    {
        var connectionString = Environment.GetEnvironmentVariable("ARION_TEST_CONNECTION");
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            return;
        }

        var options = new DbContextOptionsBuilder<ArionDbContext>()
            .UseSqlServer(connectionString)
            .Options;

        await using var db = new ArionDbContext(options);

        _ = await db.Set<UserAccount>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Credential>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Session>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<RefreshToken>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<ActivationToken>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<OneTimeCode>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Role>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<RoleInclusion>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Permission>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<RolePermission>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<AppModule>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<UserScope>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<UserFactoryAccess>().IgnoreQueryFilters().Take(1).ToListAsync();

        var systemUser = await db.UserAccounts
            .IgnoreQueryFilters()
            .SingleOrDefaultAsync(u => u.Id == ArionDbContext.SystemUserId);

        Assert.NotNull(systemUser);
        Assert.Equal(AccountType.System, systemUser.AccountType);
        Assert.False(string.IsNullOrWhiteSpace(systemUser.Email));
        Assert.False(systemUser.IsDeleted);

        var userEntityType = db.Model.FindEntityType(typeof(UserAccount));
        Assert.NotNull(userEntityType);
        Assert.NotEmpty(userEntityType.GetDeclaredQueryFilters());
    }

    [Fact]
    public async Task MasterDataTablesMapCleanlyToDatabase()
    {
        var connectionString = Environment.GetEnvironmentVariable("ARION_TEST_CONNECTION");
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            return;
        }

        var options = new DbContextOptionsBuilder<ArionDbContext>()
            .UseSqlServer(connectionString)
            .Options;

        await using var db = new ArionDbContext(options);

        _ = await db.Set<Address>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<CodeList>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<CodeValue>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Currency>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<ExchangeRate>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<PaymentTerm>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Region>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<TaxCategory>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<TaxStatus>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<TaxCode>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<TaxRate>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<TaxDeterminationRule>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<WithholdingTaxCode>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<UnitOfMeasure>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Item>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<ProductCategory>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<ProductLine>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<ProductModel>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Company>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Factory>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<Department>().IgnoreQueryFilters().Take(1).ToListAsync();
        _ = await db.Set<BusinessLimit>().IgnoreQueryFilters().Take(1).ToListAsync();
    }
}
