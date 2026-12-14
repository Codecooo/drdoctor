using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Endpoints;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Storage;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Routing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace DrDoctorApi.Tests;

public sealed class IdentityAuthIntegrationTests
{
    private const string Password = "ValidPassword123!";

    [Fact]
    public async Task Identity_bearer_login_authenticates_plan_operations_for_the_correct_owner()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();

        using var anonymousResponse = await client.GetAsync("/api/plans/mine");
        Assert.Equal(HttpStatusCode.Unauthorized, anonymousResponse.StatusCode);

        const string ownerEmail = "plan-owner@example.test";
        const string otherEmail = "another-user@example.test";
        var ownerToken = await RegisterAndLoginAsync(client, ownerEmail);
        client.DefaultRequestHeaders.Authorization =
            new AuthenticationHeaderValue("Bearer", ownerToken);

        var createRequest = new CreatePlanRequest
        {
            StageId = "auth-stage",
            Title = "Bearer-authenticated plan",
            Content = new PlanDocumentDto
            {
                Version = 1,
                Placements = []
            }
        };
        using var createResponse = await client.PostAsync(
            "/api/plans",
            JsonContent.Create(createRequest, options: PlanDocumentJson.CreateOptions()));

        Assert.Equal(HttpStatusCode.Created, createResponse.StatusCode);
        var plan = await createResponse.Content.ReadFromJsonAsync<PlanDetailDto>(
            PlanDocumentJson.CreateOptions());
        Assert.NotNull(plan);
        Assert.Equal(PlanVisibility.Private, plan.Visibility);

        await using (var context = await CreateContextAsync(app))
        {
            var user = await context.Users.SingleAsync(item => item.Email == ownerEmail);
            var storedPlan = await context.Plans.SingleAsync(item => item.Id == plan.Id);
            Assert.Equal(user.Id, storedPlan.UserId);
        }

        using var ownerRead = await client.GetAsync($"/api/plans/{plan.Id}");
        Assert.Equal(HttpStatusCode.OK, ownerRead.StatusCode);

        var otherToken = await RegisterAndLoginAsync(client, otherEmail);
        client.DefaultRequestHeaders.Authorization =
            new AuthenticationHeaderValue("Bearer", otherToken);

        using var otherUserRead = await client.GetAsync($"/api/plans/{plan.Id}");
        using var otherUserList = await client.GetAsync("/api/plans/mine");
        Assert.Equal(HttpStatusCode.NotFound, otherUserRead.StatusCode);
        var list = await otherUserList.Content.ReadFromJsonAsync<PlanListResponseDto>(
            PlanDocumentJson.CreateOptions());
        Assert.NotNull(list);
        Assert.Empty(list.Items);
    }

    private static async Task<string> RegisterAndLoginAsync(HttpClient client, string email)
    {
        using var registerResponse = await client.PostAsJsonAsync(
            "/api/auth/register",
            new { email, password = Password });
        Assert.Equal(HttpStatusCode.OK, registerResponse.StatusCode);

        using var loginResponse = await client.PostAsJsonAsync(
            "/api/auth/login?useCookies=false",
            new { email, password = Password });
        Assert.Equal(HttpStatusCode.OK, loginResponse.StatusCode);
        using var json = JsonDocument.Parse(await loginResponse.Content.ReadAsStringAsync());
        return Assert.IsType<string>(json.RootElement.GetProperty("accessToken").GetString());
    }

    private static async Task<ApplicationDbContext> CreateContextAsync(WebApplication app) =>
        await app.Services
            .GetRequiredService<IDbContextFactory<ApplicationDbContext>>()
            .CreateDbContextAsync();

    private static async Task<WebApplication> CreateAppAsync()
    {
        var builder = WebApplication.CreateBuilder();
        builder.WebHost.UseTestServer();
        builder.Services.AddDbContextFactory<ApplicationDbContext>(options =>
            options.UseInMemoryDatabase(Guid.NewGuid().ToString()));
        builder.Services
            .AddIdentityCore<ApplicationUser>(options =>
                options.User.RequireUniqueEmail = true)
            .AddEntityFrameworkStores<ApplicationDbContext>()
            .AddSignInManager()
            .AddApiEndpoints();
        builder.Services
            .AddAuthentication(IdentityConstants.BearerScheme)
            .AddBearerToken(IdentityConstants.BearerScheme);
        builder.Services.AddAuthorization();
        builder.Services.Configure<ThumbnailStorageOptions>(options =>
            options.RootPath = Path.Combine(Path.GetTempPath(), $"drdoctor-auth-thumbs-{Guid.NewGuid():N}"));
        builder.Services.AddSingleton<IPlanThumbnailStorage, LocalPlanThumbnailStorage>();
        builder.Services.ConfigureHttpJsonOptions(options =>
            PlanDocumentJson.Configure(options.SerializerOptions));

        var app = builder.Build();
        app.UseAuthentication();
        app.UseAuthorization();
        app.MapGroup("/api/auth").MapIdentityApi<ApplicationUser>();
        app.MapPlanEndpoints();

        await using var context = await CreateContextAsync(app);
        context.Stages.Add(new Stage
        {
            StageId = "auth-stage",
            Code = "1-1",
            Name = "Authentication test stage",
            Category = "MAIN",
            Status = "complete",
            Data = JsonSerializer.SerializeToElement(new { map = new { grid = new[] { new[] { 0 } } } }),
            ContentHash = "auth-stage-hash",
            SchemaVersion = 3,
            SourceRevision = "test-revision",
            UpdatedAt = DateTimeOffset.UtcNow
        });
        await context.SaveChangesAsync();

        await app.StartAsync();
        return app;
    }
}
