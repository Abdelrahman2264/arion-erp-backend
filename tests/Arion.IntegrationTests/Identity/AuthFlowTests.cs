using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Arion.Application.Identity.Auth.Requests;
using Arion.Application.Identity.Auth.Responses;
using Arion.Application.Identity.Permissions;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Arion.IntegrationTests.Identity;

public sealed class AuthFlowTests
{
    private const string AdminEmail = "admin@arion.test";
    private const string AdminPassword = "DevTest!Password123";
    private const string BaseRoute = "/api/v1/identity/auth";

    private static string? GetConnectionString() =>
        Environment.GetEnvironmentVariable("ARION_TEST_CONNECTION");

    private static WebApplicationFactory<Program> CreateFactory(string connectionString) =>
        new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Development");
            builder.UseSetting("ConnectionStrings:ArionDb", connectionString);
            builder.UseSetting("Jwt:Key", "test-signing-key-that-is-at-least-40-chars-long!");
            builder.UseSetting("Seed:AdminEmail", AdminEmail);
            builder.UseSetting("Seed:AdminPassword", AdminPassword);
            builder.UseSetting("PermissionSync:Enabled", "true");
        });

    [Fact]
    public async Task LoginMePermissionCheckRefreshReuseAndLogoutWorkEndToEnd()
    {
        var connectionString = GetConnectionString();
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            return;
        }

        await using var factory = CreateFactory(connectionString);
        using var client = factory.CreateClient();

        // Wrong password -> 401 with identity.invalid_credentials
        var badLogin = await client.PostAsJsonAsync(
            $"{BaseRoute}/login",
            new LoginRequest(AdminEmail, "WrongPassword!", "Web"));
        Assert.Equal(HttpStatusCode.Unauthorized, badLogin.StatusCode);
        using (var badDoc = JsonDocument.Parse(await badLogin.Content.ReadAsStringAsync()))
        {
            Assert.Equal("identity.invalid_credentials", badDoc.RootElement.GetProperty("errorCode").GetString());
        }

        // Permission check without token -> 401
        var unauthPerm = await client.GetAsync($"{BaseRoute}/permission-check");
        Assert.Equal(HttpStatusCode.Unauthorized, unauthPerm.StatusCode);

        // Login OK -> returns access + refresh tokens
        var loginResp = await client.PostAsJsonAsync(
            $"{BaseRoute}/login",
            new LoginRequest(AdminEmail, AdminPassword, "Web"));
        Assert.Equal(HttpStatusCode.OK, loginResp.StatusCode);
        var tokens = await loginResp.Content.ReadFromJsonAsync<AuthTokensResponse>();
        Assert.NotNull(tokens);
        Assert.False(string.IsNullOrWhiteSpace(tokens.AccessToken));
        Assert.False(string.IsNullOrWhiteSpace(tokens.RefreshToken));

        // /me works and lists platform.users.view
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", tokens.AccessToken);
        var meResp = await client.GetAsync($"{BaseRoute}/me");
        Assert.Equal(HttpStatusCode.OK, meResp.StatusCode);
        var me = await meResp.Content.ReadFromJsonAsync<MeResponse>();
        Assert.NotNull(me);
        Assert.Contains(IdentityPermissions.UsersView, me.Permissions);

        // permission-check with token -> 200
        var authPerm = await client.GetAsync($"{BaseRoute}/permission-check");
        Assert.Equal(HttpStatusCode.OK, authPerm.StatusCode);

        // Refresh rotates tokens
        var firstRefreshResp = await client.PostAsJsonAsync(
            $"{BaseRoute}/refresh",
            new RefreshRequest(tokens.RefreshToken!, null));
        Assert.Equal(HttpStatusCode.OK, firstRefreshResp.StatusCode);
        var rotatedTokens = await firstRefreshResp.Content.ReadFromJsonAsync<AuthTokensResponse>();
        Assert.NotNull(rotatedTokens);
        Assert.False(string.IsNullOrWhiteSpace(rotatedTokens.RefreshToken));

        // Reusing old refresh token fails with identity.token_reuse
        var reuseResp = await client.PostAsJsonAsync(
            $"{BaseRoute}/refresh",
            new RefreshRequest(tokens.RefreshToken!, null));
        Assert.Equal(HttpStatusCode.Unauthorized, reuseResp.StatusCode);
        using (var reuseDoc = JsonDocument.Parse(await reuseResp.Content.ReadAsStringAsync()))
        {
            Assert.Equal("identity.token_reuse", reuseDoc.RootElement.GetProperty("errorCode").GetString());
        }

        // Fresh login then logout, then refresh fails
        var login2Resp = await client.PostAsJsonAsync(
            $"{BaseRoute}/login",
            new LoginRequest(AdminEmail, AdminPassword, "Web"));
        Assert.Equal(HttpStatusCode.OK, login2Resp.StatusCode);
        var tokens2 = await login2Resp.Content.ReadFromJsonAsync<AuthTokensResponse>();
        Assert.NotNull(tokens2);

        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", tokens2.AccessToken);
        var logoutResp = await client.PostAsync($"{BaseRoute}/logout", null);
        Assert.Equal(HttpStatusCode.NoContent, logoutResp.StatusCode);

        var afterLogoutRefresh = await client.PostAsJsonAsync(
            $"{BaseRoute}/refresh",
            new RefreshRequest(tokens2.RefreshToken!, null));
        Assert.Equal(HttpStatusCode.Unauthorized, afterLogoutRefresh.StatusCode);
    }
}

