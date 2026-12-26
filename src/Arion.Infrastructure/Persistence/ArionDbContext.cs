using System.Reflection;
using Arion.Domain.Identity.Entities;
using Arion.Domain.MasterData.Entities;
using Arion.SharedKernel.Entities;
using Microsoft.EntityFrameworkCore;

namespace Arion.Infrastructure.Persistence;

public class ArionDbContext(DbContextOptions<ArionDbContext> options) : DbContext(options)
{
    public const long SystemUserId = 1;

    private static readonly MethodInfo ApplySoftDeleteFilterMethod =
        typeof(ArionDbContext).GetMethod(
            nameof(ApplySoftDeleteFilter),
            BindingFlags.NonPublic | BindingFlags.Static)!;

    public DbSet<UserAccount> UserAccounts => Set<UserAccount>();
    public DbSet<Credential> Credentials => Set<Credential>();
    public DbSet<Session> Sessions => Set<Session>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
    public DbSet<ActivationToken> ActivationTokens => Set<ActivationToken>();
    public DbSet<OneTimeCode> OneTimeCodes => Set<OneTimeCode>();
    public DbSet<Role> Roles => Set<Role>();
    public DbSet<RoleInclusion> RoleInclusions => Set<RoleInclusion>();
    public DbSet<Permission> Permissions => Set<Permission>();
    public DbSet<RolePermission> RolePermissions => Set<RolePermission>();
    public DbSet<AppModule> AppModules => Set<AppModule>();
    public DbSet<UserScope> UserScopes => Set<UserScope>();
    public DbSet<UserFactoryAccess> UserFactoryAccesses => Set<UserFactoryAccess>();

    // MasterData
    public DbSet<Address> Addresses => Set<Address>();
    public DbSet<CodeList> CodeLists => Set<CodeList>();
    public DbSet<CodeValue> CodeValues => Set<CodeValue>();
    public DbSet<Currency> Currencies => Set<Currency>();
    public DbSet<ExchangeRate> ExchangeRates => Set<ExchangeRate>();
    public DbSet<PaymentTerm> PaymentTerms => Set<PaymentTerm>();
    public DbSet<Region> Regions => Set<Region>();
    public DbSet<TaxCategory> TaxCategories => Set<TaxCategory>();
    public DbSet<TaxStatus> TaxStatuses => Set<TaxStatus>();
    public DbSet<TaxCode> TaxCodes => Set<TaxCode>();
    public DbSet<TaxRate> TaxRates => Set<TaxRate>();
    public DbSet<TaxDeterminationRule> TaxDeterminationRules => Set<TaxDeterminationRule>();
    public DbSet<WithholdingTaxCode> WithholdingTaxCodes => Set<WithholdingTaxCode>();
    public DbSet<UnitOfMeasure> UnitsOfMeasure => Set<UnitOfMeasure>();
    public DbSet<Item> Items => Set<Item>();
    public DbSet<ProductCategory> ProductCategories => Set<ProductCategory>();
    public DbSet<ProductLine> ProductLines => Set<ProductLine>();
    public DbSet<ProductModel> ProductModels => Set<ProductModel>();
    public DbSet<Company> Companies => Set<Company>();
    public DbSet<Factory> Factories => Set<Factory>();
    public DbSet<Department> Departments => Set<Department>();
    public DbSet<BusinessLimit> BusinessLimits => Set<BusinessLimit>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(ArionDbContext).Assembly);

        foreach (var entityType in modelBuilder.Model.GetEntityTypes())
        {
            if (typeof(ISoftDeletable).IsAssignableFrom(entityType.ClrType))
            {
                ApplySoftDeleteFilterMethod
                    .MakeGenericMethod(entityType.ClrType)
                    .Invoke(null, [modelBuilder]);
            }
        }
    }

    private static void ApplySoftDeleteFilter<T>(ModelBuilder modelBuilder)
        where T : class, ISoftDeletable
    {
        modelBuilder.Entity<T>().HasQueryFilter(e => !e.IsDeleted);
    }
}
