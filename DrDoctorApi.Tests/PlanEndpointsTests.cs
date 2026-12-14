using System.Net;
using System.Net.Http.Json;
using System.Security.Claims;
using System.Text.Encodings.Web;
using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Endpoints;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Plans;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DrDoctorApi.Tests;

public sealed class PlanEndpointsTests
{
    private static readonly Guid OwnerId = Guid.Parse("10000000-0000-0000-0000-000000000001");
    private static readonly Guid OtherUserId = Guid.Parse("20000000-0000-0000-0000-000000000002");

    [Fact]
    public async Task Create_sets_private_visibility_owner_and_content_version()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();
        AuthenticateAs(client, OwnerId);

        var response = await CreatePlanAsync(client);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var detail = await ReadPlanAsync(response);
        Assert.Equal("stage-a", detail.StageId);
        Assert.Equal("Plan title", detail.Title);
        Assert.Equal(PlanVisibility.Private, detail.Visibility);
        Assert.Equal(1, detail.ContentVersion);
        Assert.Equal(PlanDocumentValidator.SupportedVersion, detail.Content.Version);
        Assert.Null(detail.ParentPlanId);
        Assert.Null(detail.PublishedAt);
        Assert.NotNull(response.Headers.Location);

        await using var context = await CreateContextAsync(app);
        var storedPlan = await context.Plans.SingleAsync();
        Assert.Equal(OwnerId, storedPlan.UserId);
        Assert.Equal(PlanVisibility.Private, storedPlan.Visibility);
        Assert.Equal(detail.CreatedAt, storedPlan.UpdatedAt);
    }

    [Fact]
    public async Task Create_and_owner_list_require_authentication()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();

        using var createResponse = await CreatePlanAsync(client);
        using var listResponse = await client.GetAsync("/api/plans/mine");

        Assert.Equal(HttpStatusCode.Unauthorized, createResponse.StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, listResponse.StatusCode);
    }

    [Fact]
    public async Task Create_rejects_unknown_stages_and_out_of_bounds_positions()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();
        AuthenticateAs(client, OwnerId);

        using var unknownStageResponse = await CreatePlanAsync(client, stageId: "not-imported");
        using var invalidPositionResponse = await CreatePlanAsync(
            client,
            content: CreateDocument(x: 2, y: 1));

        Assert.Equal(HttpStatusCode.BadRequest, unknownStageResponse.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, invalidPositionResponse.StatusCode);
        using var problem = JsonDocument.Parse(await invalidPositionResponse.Content.ReadAsStringAsync());
        Assert.Contains(
            "placements[0].position.x",
            problem.RootElement.GetProperty("errors").EnumerateObject().Select(property => property.Name));
    }

    [Fact]
    public async Task Private_plan_is_visible_only_to_its_owner_and_public_plans_are_anonymous()
    {
        await using var app = await CreateAppAsync();
        using var owner = app.GetTestClient();
        using var otherUser = app.GetTestClient();
        using var anonymous = app.GetTestClient();
        AuthenticateAs(owner, OwnerId);
        AuthenticateAs(otherUser, OtherUserId);

        var created = await CreatePlanAsync(owner);
        var privatePlan = await ReadPlanAsync(created);
        using var ownerResponse = await owner.GetAsync($"/api/plans/{privatePlan.Id}");
        using var otherUserResponse = await otherUser.GetAsync($"/api/plans/{privatePlan.Id}");
        using var anonymousResponse = await anonymous.GetAsync($"/api/plans/{privatePlan.Id}");

        Assert.Equal(HttpStatusCode.OK, ownerResponse.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, otherUserResponse.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, anonymousResponse.StatusCode);

        await using (var context = await CreateContextAsync(app))
        {
            var plan = await context.Plans.SingleAsync(item => item.Id == privatePlan.Id);
            plan.Visibility = PlanVisibility.Public;
            await context.SaveChangesAsync();
        }

        using var publicResponse = await anonymous.GetAsync($"/api/plans/{privatePlan.Id}");
        Assert.Equal(HttpStatusCode.OK, publicResponse.StatusCode);
    }

    [Fact]
    public async Task Owner_list_is_paginated_and_never_includes_other_users_plans()
    {
        await using var app = await CreateAppAsync();
        using var owner = app.GetTestClient();
        using var otherUser = app.GetTestClient();
        AuthenticateAs(owner, OwnerId);
        AuthenticateAs(otherUser, OtherUserId);

        using var first = await CreatePlanAsync(owner, title: "First");
        using var second = await CreatePlanAsync(owner, title: "Second");
        using var third = await CreatePlanAsync(otherUser, title: "Other user's plan");

        using var response = await owner.GetAsync("/api/plans/mine?page=1&pageSize=1");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PlanListResponseDto>(
            PlanDocumentJson.CreateOptions());
        Assert.NotNull(result);
        Assert.Equal(1, result.Page);
        Assert.Equal(1, result.PageSize);
        Assert.Equal(2, result.TotalCount);
        Assert.Equal(2, result.TotalPages);
        Assert.DoesNotContain(result.Items, item => item.Title == "Other user's plan");
    }

    [Fact]
    public async Task Update_changes_mutable_fields_and_preserves_owner_stage_and_fork_lineage()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();
        AuthenticateAs(client, OwnerId);

        using var createResponse = await CreatePlanAsync(client);
        var created = await ReadPlanAsync(createResponse);
        var parentId = Guid.NewGuid();

        await using (var context = await CreateContextAsync(app))
        {
            var plan = await context.Plans.SingleAsync(item => item.Id == created.Id);
            var parent = new Plan
            {
                Id = parentId,
                UserId = OwnerId,
                StageId = "stage-a",
                Title = "Parent",
                Content = JsonSerializer.SerializeToElement(
                    CreateDocument(),
                    PlanDocumentJson.CreateOptions()),
                CreatedAt = created.CreatedAt,
                UpdatedAt = created.CreatedAt
            };
            context.Plans.Add(parent);
            plan.ParentPlan = parent;
            plan.PublishedAt = DateTimeOffset.UtcNow;
            plan.Visibility = PlanVisibility.Public;
            await context.SaveChangesAsync();
        }

        var updateRequest = new UpdatePlanRequest
        {
            Title = "Updated title",
            Description = "Updated description",
            VideoUrl = "https://example.test/video",
            Content = CreateDocument(x: 1, y: 1)
        };
        using var updateResponse = await client.PutAsync(
            $"/api/plans/{created.Id}",
            JsonContent.Create(updateRequest, options: PlanDocumentJson.CreateOptions()));

        Assert.Equal(HttpStatusCode.OK, updateResponse.StatusCode);
        var updated = await ReadPlanAsync(updateResponse);
        Assert.Equal("Updated title", updated.Title);
        Assert.Equal("Updated description", updated.Description);
        Assert.Equal("https://example.test/video", updated.VideoUrl);
        Assert.Equal("stage-a", updated.StageId);
        Assert.Equal(parentId, updated.ParentPlanId);
        Assert.Equal(PlanVisibility.Public, updated.Visibility);
        Assert.NotNull(updated.PublishedAt);

        await using var updatedContext = await CreateContextAsync(app);
        var storedPlan = await updatedContext.Plans.SingleAsync(item => item.Id == created.Id);
        Assert.Equal(OwnerId, storedPlan.UserId);
        Assert.Equal(created.CreatedAt, storedPlan.CreatedAt);
        Assert.Equal(PlanVisibility.Public, storedPlan.Visibility);
    }

    [Fact]
    public async Task Only_owner_can_update_or_delete_a_plan()
    {
        await using var app = await CreateAppAsync();
        using var owner = app.GetTestClient();
        using var otherUser = app.GetTestClient();
        AuthenticateAs(owner, OwnerId);
        AuthenticateAs(otherUser, OtherUserId);

        using var created = await CreatePlanAsync(owner);
        var plan = await ReadPlanAsync(created);
        var updateRequest = new UpdatePlanRequest
        {
            Title = "Changed",
            Content = CreateDocument()
        };

        using var unauthorizedUpdate = await otherUser.PutAsync(
            $"/api/plans/{plan.Id}",
            JsonContent.Create(updateRequest, options: PlanDocumentJson.CreateOptions()));
        using var unauthorizedDelete = await otherUser.DeleteAsync($"/api/plans/{plan.Id}");

        Assert.Equal(HttpStatusCode.NotFound, unauthorizedUpdate.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, unauthorizedDelete.StatusCode);

        using var deleteResponse = await owner.DeleteAsync($"/api/plans/{plan.Id}");
        Assert.Equal(HttpStatusCode.NoContent, deleteResponse.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await owner.GetAsync($"/api/plans/{plan.Id}")).StatusCode);
    }

    [Fact]
    public async Task Invalid_update_does_not_change_the_stored_plan()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();
        AuthenticateAs(client, OwnerId);

        using var createResponse = await CreatePlanAsync(client);
        var created = await ReadPlanAsync(createResponse);
        var invalidRequest = new UpdatePlanRequest
        {
            Title = " ",
            Content = CreateDocument() with { Version = 2 }
        };

        using var updateResponse = await client.PutAsync(
            $"/api/plans/{created.Id}",
            JsonContent.Create(invalidRequest, options: PlanDocumentJson.CreateOptions()));

        Assert.Equal(HttpStatusCode.BadRequest, updateResponse.StatusCode);
        await using var context = await CreateContextAsync(app);
        var storedPlan = await context.Plans.SingleAsync(item => item.Id == created.Id);
        Assert.Equal(created.Title, storedPlan.Title);
        Assert.Equal(created.UpdatedAt, storedPlan.UpdatedAt);
    }

    [Fact]
    public async Task Create_rejects_empty_titles_and_non_http_video_urls()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();
        AuthenticateAs(client, OwnerId);
        var request = new CreatePlanRequest
        {
            StageId = "stage-a",
            Title = " ",
            VideoUrl = "javascript:alert(1)",
            Content = CreateDocument()
        };

        using var response = await client.PostAsync(
            "/api/plans",
            JsonContent.Create(request, options: PlanDocumentJson.CreateOptions()));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var problem = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var errors = problem.RootElement.GetProperty("errors");
        Assert.True(errors.TryGetProperty("title", out _));
        Assert.True(errors.TryGetProperty("videoUrl", out _));
    }

    [Fact]
    public async Task Publish_is_idempotent_and_preserves_the_first_publication_timestamp()
    {
        await using var app = await CreateAppAsync();
        using var owner = app.GetTestClient();
        using var anonymous = app.GetTestClient();
        AuthenticateAs(owner, OwnerId);

        using var createResponse = await CreatePlanAsync(owner);
        var created = await ReadPlanAsync(createResponse);

        using var firstPublishResponse = await owner.PutAsync(
            $"/api/plans/{created.Id}/publish",
            content: null);
        Assert.Equal(HttpStatusCode.OK, firstPublishResponse.StatusCode);
        var firstPublished = await ReadPlanAsync(firstPublishResponse);
        Assert.Equal(PlanVisibility.Public, firstPublished.Visibility);
        Assert.NotNull(firstPublished.PublishedAt);

        using var repeatedPublishResponse = await owner.PutAsync(
            $"/api/plans/{created.Id}/publish",
            content: null);
        var repeatedPublished = await ReadPlanAsync(repeatedPublishResponse);
        Assert.Equal(firstPublished.PublishedAt, repeatedPublished.PublishedAt);
        Assert.Equal(firstPublished.UpdatedAt, repeatedPublished.UpdatedAt);

        using var unpublishResponse = await owner.PutAsync(
            $"/api/plans/{created.Id}/unpublish",
            content: null);
        var unpublished = await ReadPlanAsync(unpublishResponse);
        Assert.Equal(PlanVisibility.Private, unpublished.Visibility);
        Assert.Equal(firstPublished.PublishedAt, unpublished.PublishedAt);
        Assert.Equal(
            HttpStatusCode.NotFound,
            (await anonymous.GetAsync($"/api/plans/{created.Id}")).StatusCode);

        using var republishResponse = await owner.PutAsync(
            $"/api/plans/{created.Id}/publish",
            content: null);
        var republished = await ReadPlanAsync(republishResponse);
        Assert.Equal(PlanVisibility.Public, republished.Visibility);
        Assert.Equal(firstPublished.PublishedAt, republished.PublishedAt);
    }

    [Fact]
    public async Task Public_listing_is_anonymous_stage_filtered_and_excludes_private_plans()
    {
        await using var app = await CreateAppAsync();
        using var owner = app.GetTestClient();
        using var otherUser = app.GetTestClient();
        using var anonymous = app.GetTestClient();
        AuthenticateAs(owner, OwnerId);
        AuthenticateAs(otherUser, OtherUserId);

        using var publicStageAResponse = await CreatePlanAsync(owner, title: "Public A");
        using var privateStageAResponse = await CreatePlanAsync(owner, title: "Private A");
        using var publicStageBResponse = await CreatePlanAsync(
            otherUser,
            stageId: "stage-b",
            title: "Public B");
        var publicStageA = await ReadPlanAsync(publicStageAResponse);
        var publicStageB = await ReadPlanAsync(publicStageBResponse);
        using var publishA = await owner.PutAsync(
            $"/api/plans/{publicStageA.Id}/publish",
            content: null);
        using var publishB = await otherUser.PutAsync(
            $"/api/plans/{publicStageB.Id}/publish",
            content: null);

        using var response = await anonymous.GetAsync(
            "/api/plans/public?page=1&pageSize=10&stageId=stage-a");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PlanListResponseDto>(
            PlanDocumentJson.CreateOptions());
        Assert.NotNull(result);
        var item = Assert.Single(result.Items);
        Assert.Equal("Public A", item.Title);
        Assert.Equal(1, result.TotalCount);
        Assert.Equal(PlanVisibility.Public, item.Visibility);
    }

    [Fact]
    public async Task Only_the_owner_can_publish_or_unpublish()
    {
        await using var app = await CreateAppAsync();
        using var owner = app.GetTestClient();
        using var otherUser = app.GetTestClient();
        using var anonymous = app.GetTestClient();
        AuthenticateAs(owner, OwnerId);
        AuthenticateAs(otherUser, OtherUserId);

        using var createResponse = await CreatePlanAsync(owner);
        var created = await ReadPlanAsync(createResponse);

        using var otherUserPublish = await otherUser.PutAsync(
            $"/api/plans/{created.Id}/publish",
            content: null);
        using var anonymousUnpublish = await anonymous.PutAsync(
            $"/api/plans/{created.Id}/unpublish",
            content: null);

        Assert.Equal(HttpStatusCode.NotFound, otherUserPublish.StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, anonymousUnpublish.StatusCode);
    }

    [Fact]
    public async Task Fork_copies_a_public_plan_as_a_private_independent_snapshot()
    {
        await using var app = await CreateAppAsync();
        using var owner = app.GetTestClient();
        using var forkOwner = app.GetTestClient();
        AuthenticateAs(owner, OwnerId);
        AuthenticateAs(forkOwner, OtherUserId);

        using var createResponse = await CreatePlanAsync(
            owner,
            title: "Source plan",
            description: "Source description",
            videoUrl: "https://example.test/source",
            content: CreateDocument());
        var source = await ReadPlanAsync(createResponse);
        using var publishResponse = await owner.PutAsync(
            $"/api/plans/{source.Id}/publish",
            content: null);
        Assert.Equal(HttpStatusCode.OK, publishResponse.StatusCode);

        using var forkResponse = await forkOwner.PostAsync(
            $"/api/plans/{source.Id}/fork",
            content: null);

        Assert.Equal(HttpStatusCode.Created, forkResponse.StatusCode);
        Assert.NotNull(forkResponse.Headers.Location);
        var fork = await ReadPlanAsync(forkResponse);
        Assert.NotEqual(source.Id, fork.Id);
        Assert.Equal(source.Id, fork.ParentPlanId);
        Assert.Equal(source.StageId, fork.StageId);
        Assert.Equal(source.Title, fork.Title);
        Assert.Equal(source.Description, fork.Description);
        Assert.Equal(source.VideoUrl, fork.VideoUrl);
        Assert.Equal(PlanVisibility.Private, fork.Visibility);
        Assert.Null(fork.PublishedAt);
        Assert.Equal(source.Content.Notes, fork.Content.Notes);

        await using (var context = await CreateContextAsync(app))
        {
            var storedFork = await context.Plans.SingleAsync(plan => plan.Id == fork.Id);
            Assert.Equal(OtherUserId, storedFork.UserId);
            Assert.Equal(source.ContentVersion, storedFork.ContentVersion);
        }

        using var updateForkResponse = await forkOwner.PutAsync(
            $"/api/plans/{fork.Id}",
            JsonContent.Create(
                new UpdatePlanRequest
                {
                    Title = "Edited fork",
                    Content = CreateDocument() with { Notes = "Fork-specific notes" }
                },
                options: PlanDocumentJson.CreateOptions()));
        Assert.Equal(HttpStatusCode.OK, updateForkResponse.StatusCode);

        using var sourceResponse = await owner.GetAsync($"/api/plans/{source.Id}");
        using var updatedForkResponse = await forkOwner.GetAsync($"/api/plans/{fork.Id}");
        var unchangedSource = await ReadPlanAsync(sourceResponse);
        var updatedFork = await ReadPlanAsync(updatedForkResponse);
        Assert.Equal("Source plan", unchangedSource.Title);
        Assert.Equal("Plan notes", unchangedSource.Content.Notes);
        Assert.Equal("Edited fork", updatedFork.Title);
        Assert.Equal("Fork-specific notes", updatedFork.Content.Notes);

        using var sourceDeleteResponse = await owner.DeleteAsync($"/api/plans/{source.Id}");
        using var forkAfterParentDeletion = await forkOwner.GetAsync($"/api/plans/{fork.Id}");
        Assert.Equal(HttpStatusCode.NoContent, sourceDeleteResponse.StatusCode);
        Assert.Equal(HttpStatusCode.OK, forkAfterParentDeletion.StatusCode);
    }

    [Fact]
    public async Task Only_public_plans_can_be_forked_and_forking_requires_authentication()
    {
        await using var app = await CreateAppAsync();
        using var owner = app.GetTestClient();
        using var otherUser = app.GetTestClient();
        using var anonymous = app.GetTestClient();
        AuthenticateAs(owner, OwnerId);
        AuthenticateAs(otherUser, OtherUserId);

        using var createResponse = await CreatePlanAsync(owner);
        var privatePlan = await ReadPlanAsync(createResponse);
        using var ownerFork = await owner.PostAsync(
            $"/api/plans/{privatePlan.Id}/fork",
            content: null);
        using var otherUserFork = await otherUser.PostAsync(
            $"/api/plans/{privatePlan.Id}/fork",
            content: null);
        using var anonymousFork = await anonymous.PostAsync(
            $"/api/plans/{privatePlan.Id}/fork",
            content: null);

        Assert.Equal(HttpStatusCode.NotFound, ownerFork.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, otherUserFork.StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, anonymousFork.StatusCode);
    }

    private static async Task<HttpResponseMessage> CreatePlanAsync(
        HttpClient client,
        string stageId = "stage-a",
        string title = "Plan title",
        string? description = null,
        string? videoUrl = null,
        PlanDocumentDto? content = null) =>
        await client.PostAsync(
            "/api/plans",
            JsonContent.Create(
                new CreatePlanRequest
                {
                    StageId = stageId,
                    Title = title,
                    Description = description,
                    VideoUrl = videoUrl,
                    Content = content ?? CreateDocument()
                },
                options: PlanDocumentJson.CreateOptions()));

    private static async Task<PlanDetailDto> ReadPlanAsync(HttpResponseMessage response)
    {
        var detail = await response.Content.ReadFromJsonAsync<PlanDetailDto>(
            PlanDocumentJson.CreateOptions());
        Assert.NotNull(detail);
        return detail;
    }

    private static PlanDocumentDto CreateDocument(int x = 1, int y = 1) => new()
    {
        Version = PlanDocumentValidator.SupportedVersion,
        Notes = "Plan notes",
        Placements =
        [
            new PlanPlacementDto
            {
                Id = "placement-1",
                OperatorId = "operator-test-1",
                Position = new PlanPositionDto { X = x, Y = y },
                Direction = CardinalDirection.Right,
                DeploymentOrder = 1
            }
        ]
    };

    private static void AuthenticateAs(HttpClient client, Guid userId) =>
        client.DefaultRequestHeaders.Add("X-Test-User", userId.ToString());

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
            .AddAuthentication(TestAuthenticationHandler.SchemeName)
            .AddScheme<AuthenticationSchemeOptions, TestAuthenticationHandler>(
                TestAuthenticationHandler.SchemeName,
                _ => { });
        builder.Services.AddAuthorization();
        builder.Services.ConfigureHttpJsonOptions(options =>
            PlanDocumentJson.Configure(options.SerializerOptions));

        var app = builder.Build();
        app.UseAuthentication();
        app.UseAuthorization();
        app.MapPlanEndpoints();

        await using var context = await CreateContextAsync(app);
        context.Stages.AddRange(new Stage
        {
            StageId = "stage-a",
            Code = "1-1",
            Name = "Test stage",
            Category = "MAIN",
            Status = "complete",
            Data = JsonSerializer.SerializeToElement(new
            {
                map = new
                {
                    grid = new[]
                    {
                        new[] { 0, 1 },
                        new[] { 2, 3 }
                    }
                }
            }),
            ContentHash = "stage-hash",
            SchemaVersion = 3,
            SourceRevision = "source-revision",
            UpdatedAt = DateTimeOffset.UtcNow
        }, new Stage
        {
            StageId = "stage-b",
            Code = "1-2",
            Name = "Second test stage",
            Category = "MAIN",
            Status = "complete",
            Data = JsonSerializer.SerializeToElement(new
            {
                map = new
                {
                    grid = new[]
                    {
                        new[] { 0, 1 },
                        new[] { 2, 3 }
                    }
                }
            }),
            ContentHash = "stage-hash-b",
            SchemaVersion = 3,
            SourceRevision = "source-revision",
            UpdatedAt = DateTimeOffset.UtcNow
        });
        await context.SaveChangesAsync();

        await app.StartAsync();
        return app;
    }

    private sealed class TestAuthenticationHandler(
        IOptionsMonitor<AuthenticationSchemeOptions> options,
        ILoggerFactory logger,
        UrlEncoder encoder)
        : AuthenticationHandler<AuthenticationSchemeOptions>(options, logger, encoder)
    {
        public const string SchemeName = "Test";

        protected override Task<AuthenticateResult> HandleAuthenticateAsync()
        {
            var rawUserId = Request.Headers["X-Test-User"].FirstOrDefault();
            if (!Guid.TryParse(rawUserId, out var userId))
            {
                return Task.FromResult(AuthenticateResult.NoResult());
            }

            var claims = new[]
            {
                new Claim(ClaimTypes.NameIdentifier, userId.ToString()),
                new Claim(ClaimTypes.Name, "Test user")
            };
            var identity = new ClaimsIdentity(claims, Scheme.Name);
            var principal = new ClaimsPrincipal(identity);
            var ticket = new AuthenticationTicket(principal, Scheme.Name);
            return Task.FromResult(AuthenticateResult.Success(ticket));
        }
    }
}
