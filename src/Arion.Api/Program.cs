using Arion.Api.Extensions;
using Arion.Api.Middleware;
using Arion.Api.Services;
using Arion.Application;
using Arion.Application.Common.Interfaces;
using Arion.Application.Common.Security;
using Arion.Application.Identity.Auth;
using Arion.Infrastructure;
using Arion.Infrastructure.Identity;
using Arion.Infrastructure.Persistence;
using Arion.SharedKernel.Abstractions;
using Serilog;

var builder = WebApplication.CreateBuilder(args);

builder.Host.UseSerilog((ctx, cfg) => cfg.ReadFrom.Configuration(ctx.Configuration));

var jwtSettings = builder.Configuration.GetSection(JwtSettings.SectionName).Get<JwtSettings>() ?? new JwtSettings();
if (string.IsNullOrWhiteSpace(jwtSettings.Key) || jwtSettings.Key.Length < 32)
{
    throw new InvalidOperationException("Configuration error: 'Jwt:Key' must be configured and at least 32 characters long.");
}
// Test Comment From Ayman Machine

var connectionString = builder.Configuration.GetConnectionString("ArionDb");
if (string.IsNullOrWhiteSpace(connectionString))
{
    throw new InvalidOperationException("Configuration error: 'ConnectionStrings:ArionDb' is required.");
}

var authSettings = builder.Configuration.GetSection(AuthSettings.SectionName).Get<AuthSettings>() ?? new AuthSettings();
var permissionSyncSettings = builder.Configuration.GetSection(PermissionSyncSettings.SectionName).Get<PermissionSyncSettings>() ?? new PermissionSyncSettings();

builder.Services.AddSingleton(authSettings);
builder.Services.AddSingleton(permissionSyncSettings);
builder.Services.AddApplication();
builder.Services.AddInfrastructure(connectionString, jwtSettings);
builder.Services.AddScoped<ICurrentUser, CurrentUser>();
builder.Services.AddApiServices(builder.Configuration, builder.Environment);
builder.Services.AddHostedService<PermissionSyncHostedService>();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    var adminEmail = builder.Configuration["Seed:AdminEmail"];
    var adminPassword = builder.Configuration["Seed:AdminPassword"];
    if (!string.IsNullOrWhiteSpace(adminEmail) && !string.IsNullOrWhiteSpace(adminPassword))
    {
        using var scope = app.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ArionDbContext>();
        var hasher = scope.ServiceProvider.GetRequiredService<IPasswordHasher>();
        var clock = scope.ServiceProvider.GetRequiredService<IClock>();
        await DevelopmentSeeder.SeedAsync(db, hasher, adminEmail, adminPassword, clock.UtcNow);
    }
}

app.UseMiddleware<ExceptionHandlingMiddleware>();
app.UseMiddleware<CorrelationIdMiddleware>();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(options => options.SwaggerEndpoint("/swagger/v1/swagger.json", "Arion ERP API v1"));
}
else
{
    app.UseHttpsRedirection();
    app.UseHsts();
}

app.UseCors(ServiceCollectionExtensions.WebCorsPolicy);
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/health", () => Results.Ok(new { status = "ok" })).AllowAnonymous();
app.MapControllers();

app.Run();

public partial class Program { }
