using System.Net;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Arion.IntegrationTests.Api;

public sealed class HealthTests
{
    private static WebApplicationFactory<Program> CreateFactory() =>
        new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseSetting("ConnectionStrings:ArionDb", "Server=localhost;Database=ArionDb_Test;Trusted_Connection=True;TrustServerCertificate=True;");
            builder.UseSetting("Jwt:Key", "test-signing-key-that-is-at-least-40-chars-long!");
            builder.UseSetting("Seed:AdminEmail", "");
            builder.UseSetting("Seed:AdminPassword", "");
            builder.UseSetting("PermissionSync:Enabled", "false");
        });

    [Fact]
    public async Task HealthEndpointReturnsOk()
    {
        await using var factory = CreateFactory();
        using var client = factory.CreateClient();

        var response = await client.GetAsync("/health");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task UnknownRouteReturnsNotFoundWithoutStackTrace()
    {
        await using var factory = CreateFactory();
        using var client = factory.CreateClient();

        var response = await client.GetAsync("/api/v1/anything-not-existing");
        var body = await response.Content.ReadAsStringAsync();

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        Assert.DoesNotContain("Exception", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("   at ", body, StringComparison.Ordinal);
    }
}
