using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Claims;
using System.Text;
using System.Text.Encodings.Web;
using System.Text.Json;
using DrDoctorApi.Contracts.Operators;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Contracts.Stages;
using DrDoctorApi.Contracts.Tags;
using DrDoctorApi.Endpoints;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Storage;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DrDoctorApi.Tests;

public sealed class CommunityEndpointsTests
{
    private static readonly Guid OwnerId = Guid.Parse("10000000-0000-0000-0000-000000000001");
    private static readonly Guid OtherUserId = Guid.Parse("20000000-0000-0000-0000-000000000002");

    [Fact]
    public async Task Stars_require_auth_reject_private_plans_and_are_idempotent()
    {
        await using var fixture = await CreateFixtureAsync();
        using var owner = fixture.CreateClient(OwnerId);
        using var other = fixture.CreateClient(OtherUserId);
        using var anon = fixture.CreateClient();

        var plan = await CreatePlanAsync(owner);

        // Private plan cannot be starred (even by owner) and anonymous gets 401
        Assert.Equal(HttpStatusCode.Unauthorized, (await anon.PutAsync($"/api/plans/{plan.Id}/star", null)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await owner.PutAsync($"/api/plans/{plan.Id}/star", null)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await other.PutAsync($"/api/plans/{plan.Id}/star", null)).StatusCode);

        await owner.PutAsync($"/api/plans/{plan.Id}/publish", null);

        // Put twice -> idempotent
        var star1 = await (await other.PutAsync($"/api/plans/{plan.Id}/star", null)).Content.ReadFromJsonAsync<PlanStarStatusDto>();
        var star2 = await (await other.PutAsync($"/api/plans/{plan.Id}/star", null)).Content.ReadFromJsonAsync<PlanStarStatusDto>();
        Assert.Equal(new PlanStarStatusDto(true, 1), star1);
        Assert.Equal(new PlanStarStatusDto(true, 1), star2);

        // Unpublish retains star row in DB while hiding public star endpoints
        await owner.PutAsync($"/api/plans/{plan.Id}/unpublish", null);
        Assert.Equal(HttpStatusCode.NotFound, (await other.PutAsync($"/api/plans/{plan.Id}/star", null)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await other.DeleteAsync($"/api/plans/{plan.Id}/star")).StatusCode);

        // Republish restores star count
        await owner.PutAsync($"/api/plans/{plan.Id}/publish", null);
        var planDetail = await other.GetFromJsonAsync<PlanDetailDto>($"/api/plans/{plan.Id}", PlanDocumentJson.CreateOptions());
        Assert.NotNull(planDetail);
        Assert.Equal(1, planDetail.StarCount);
        Assert.True(planDetail.IsStarred);

        // Delete twice -> idempotent
        var unstar1 = await (await other.DeleteAsync($"/api/plans/{plan.Id}/star")).Content.ReadFromJsonAsync<PlanStarStatusDto>();
        var unstar2 = await (await other.DeleteAsync($"/api/plans/{plan.Id}/star")).Content.ReadFromJsonAsync<PlanStarStatusDto>();
        Assert.Equal(new PlanStarStatusDto(false, 0), unstar1);
        Assert.Equal(new PlanStarStatusDto(false, 0), unstar2);
    }

    [Fact]
    public async Task Comments_enforce_public_visibility_author_ownership_validation_and_soft_delete()
    {
        await using var fixture = await CreateFixtureAsync();
        using var owner = fixture.CreateClient(OwnerId);
        using var other = fixture.CreateClient(OtherUserId);
        using var anon = fixture.CreateClient();

        var plan = await CreatePlanAsync(owner);

        // Private plan denies comment list/post
        Assert.Equal(HttpStatusCode.NotFound, (await anon.GetAsync($"/api/plans/{plan.Id}/comments")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await anon.PostAsJsonAsync($"/api/plans/{plan.Id}/comments", new { content = "hi" })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await other.PostAsJsonAsync($"/api/plans/{plan.Id}/comments", new { content = "hi" })).StatusCode);

        await owner.PutAsync($"/api/plans/{plan.Id}/publish", null);

        // Validation: empty/whitespace and >2000 rejected
        Assert.Equal(HttpStatusCode.BadRequest, (await other.PostAsJsonAsync($"/api/plans/{plan.Id}/comments", new { content = "   " })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await other.PostAsJsonAsync($"/api/plans/{plan.Id}/comments", new { content = new string('a', 2001) })).StatusCode);

        // Create two comments; trimmed on save
        var c1Resp = await other.PostAsJsonAsync($"/api/plans/{plan.Id}/comments", new { content = "  First comment  " });
        Assert.Equal(HttpStatusCode.Created, c1Resp.StatusCode);
        var c1 = await c1Resp.Content.ReadFromJsonAsync<PlanCommentDto>();
        Assert.NotNull(c1);
        Assert.Equal("First comment", c1.Content);
        Assert.Equal("other-user", c1.Author.UserName);

        var c2Resp = await owner.PostAsJsonAsync($"/api/plans/{plan.Id}/comments", new { content = "Second comment" });
        Assert.Equal(HttpStatusCode.Created, c2Resp.StatusCode);
        var c2 = await c2Resp.Content.ReadFromJsonAsync<PlanCommentDto>();
        Assert.NotNull(c2);

        // Edit/delete restricted to author
        Assert.Equal(HttpStatusCode.Forbidden, (await owner.PatchAsJsonAsync($"/api/plans/{plan.Id}/comments/{c1.Id}", new { content = "hijack" })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await owner.DeleteAsync($"/api/plans/{plan.Id}/comments/{c1.Id}")).StatusCode);

        var patchResp = await other.PatchAsJsonAsync($"/api/plans/{plan.Id}/comments/{c1.Id}", new { content = "  Edited first  " });
        Assert.Equal(HttpStatusCode.OK, patchResp.StatusCode);
        var edited = await patchResp.Content.ReadFromJsonAsync<PlanCommentDto>();
        Assert.NotNull(edited);
        Assert.Equal("Edited first", edited.Content);
        Assert.NotNull(edited.UpdatedAt);

        // Soft delete c2 -> hidden from list and count
        Assert.Equal(HttpStatusCode.NoContent, (await owner.DeleteAsync($"/api/plans/{plan.Id}/comments/{c2.Id}")).StatusCode);

        var list = await anon.GetFromJsonAsync<PaginatedResponseDto<PlanCommentDto>>($"/api/plans/{plan.Id}/comments?page=1&pageSize=20");
        Assert.NotNull(list);
        var remaining = Assert.Single(list.Items);
        Assert.Equal(c1.Id, remaining.Id);
        Assert.Equal(1, list.TotalCount);

        var detail = await anon.GetFromJsonAsync<PlanDetailDto>($"/api/plans/{plan.Id}", PlanDocumentJson.CreateOptions());
        Assert.NotNull(detail);
        Assert.Equal(1, detail.CommentCount);

        // Unpublish hides comments without deleting them; republish exposes again
        await owner.PutAsync($"/api/plans/{plan.Id}/unpublish", null);
        Assert.Equal(HttpStatusCode.NotFound, (await anon.GetAsync($"/api/plans/{plan.Id}/comments")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await other.PatchAsJsonAsync($"/api/plans/{plan.Id}/comments/{c1.Id}", new { content = "edit while private" })).StatusCode);

        await owner.PutAsync($"/api/plans/{plan.Id}/publish", null);
        var afterRepublish = await anon.GetFromJsonAsync<PaginatedResponseDto<PlanCommentDto>>($"/api/plans/{plan.Id}/comments");
        Assert.NotNull(afterRepublish);
        Assert.Single(afterRepublish.Items);
    }

    [Fact]
    public async Task Tags_list_and_slug_endpoints_return_only_active_tags_ordered_by_display_order()
    {
        await using var fixture = await CreateFixtureAsync();
        using var anon = fixture.CreateClient();

        await using (var context = await fixture.CreateContextAsync())
        {
            context.Tags.Add(new Tag
            {
                Id = Guid.NewGuid(),
                Name = "Inactive",
                Slug = "inactive-tag",
                IsActive = false,
                DisplayOrder = 0
            });
            await context.SaveChangesAsync();
        }

        var tags = await anon.GetFromJsonAsync<List<TagDto>>("/api/tags");
        Assert.NotNull(tags);
        Assert.Equal(10, tags.Count);
        Assert.Equal("1p-relay", tags[0].Slug);
        Assert.Equal("no-6-star", tags[^1].Slug);

        var single = await anon.GetFromJsonAsync<TagDto>("/api/tags/afk");
        Assert.NotNull(single);
        Assert.Equal("AFK", single.Name);

        Assert.Equal(HttpStatusCode.NotFound, (await anon.GetAsync("/api/tags/inactive-tag")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await anon.GetAsync("/api/tags/does-not-exist")).StatusCode);
    }

    [Fact]
    public async Task Operators_catalog_endpoints_filter_paginate_and_preserve_detail_jsonb()
    {
        await using var fixture = await CreateFixtureAsync();
        using var anon = fixture.CreateClient();

        var listResponse = await anon.GetAsync("/api/operators?profession=caster&rarity=5&position=ranged");
        Assert.Equal(HttpStatusCode.OK, listResponse.StatusCode);
        var rawListJson = await listResponse.Content.ReadAsStringAsync();
        using (var doc = JsonDocument.Parse(rawListJson))
        {
            var first = doc.RootElement.GetProperty("items")[0];
            Assert.False(first.TryGetProperty("data", out _));
        }

        var list = await listResponse.Content.ReadFromJsonAsync<PaginatedResponseDto<OperatorListItemDto>>();
        Assert.NotNull(list);
        var item = Assert.Single(list.Items);
        Assert.Equal("char_002_amiya", item.OperatorId);
        Assert.Null(item.AvatarUrl);

        var detail = await anon.GetFromJsonAsync<OperatorDetailDto>("/api/operators/char_002_amiya");
        Assert.NotNull(detail);
        Assert.Equal("char_002_amiya", detail.OperatorId);
        Assert.Equal(2, detail.Data.GetProperty("phases").GetArrayLength());
        Assert.Equal(HttpStatusCode.NotFound, (await anon.GetAsync("/api/operators/char_unknown")).StatusCode);
    }

    [Fact]
    public async Task Thumbnails_validate_signatures_size_visibility_ownership_replacement_and_deletion()
    {
        await using var fixture = await CreateFixtureAsync();
        using var owner = fixture.CreateClient(OwnerId);
        using var other = fixture.CreateClient(OtherUserId);
        using var anon = fixture.CreateClient();

        var plan = await CreatePlanAsync(owner);

        // Reject invalid signatures (SVG, plain text) and empty/oversized payloads
        var svgBytes = Encoding.UTF8.GetBytes("<svg xmlns='http://www.w3.org/2000/svg'></svg>");
        Assert.Equal(HttpStatusCode.BadRequest, (await UploadThumbnailAsync(owner, plan.Id, svgBytes, "fake.png", "image/png")).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await UploadThumbnailAsync(owner, plan.Id, [], "empty.png", "image/png")).StatusCode);

        var oversizedPng = CreateValidPng(5 * 1024 * 1024 + 10);
        Assert.Equal(HttpStatusCode.BadRequest, (await UploadThumbnailAsync(owner, plan.Id, oversizedPng, "big.png", "image/png")).StatusCode);

        // Non-owner and anonymous denied
        var validPng = CreateValidPng(128);
        Assert.Equal(HttpStatusCode.Unauthorized, (await UploadThumbnailAsync(anon, plan.Id, validPng, "thumb.png", "image/png")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await UploadThumbnailAsync(other, plan.Id, validPng, "thumb.png", "image/png")).StatusCode);

        // Upload valid PNG (even > 1 MiB to ensure thumbnail route overrides Kestrel 1 MiB limit)
        var largeValidPng = CreateValidPng(1500 * 1024);
        var uploadResp = await UploadThumbnailAsync(owner, plan.Id, largeValidPng, "../../evil.png", "application/octet-stream");
        Assert.Equal(HttpStatusCode.OK, uploadResp.StatusCode);
        var thumbDto = await uploadResp.Content.ReadFromJsonAsync<PlanThumbnailDto>();
        Assert.NotNull(thumbDto);
        Assert.Equal("image/png", thumbDto.ContentType);
        Assert.Equal($"/api/plans/{plan.Id}/thumbnail", thumbDto.ThumbnailUrl);

        string firstStorageKey;
        await using (var context = await fixture.CreateContextAsync())
        {
            var stored = await context.Plans.SingleAsync(p => p.Id == plan.Id);
            firstStorageKey = stored.ThumbnailKey!;
            Assert.DoesNotContain("evil", firstStorageKey);
            Assert.True(File.Exists(Path.Combine(fixture.ThumbnailRootPath, firstStorageKey)));
        }

        // Private plan thumbnail visible to owner only
        using (var ownerGet = await owner.GetAsync($"/api/plans/{plan.Id}/thumbnail"))
        {
            Assert.Equal(HttpStatusCode.OK, ownerGet.StatusCode);
            Assert.Equal("image/png", ownerGet.Content.Headers.ContentType?.MediaType);
            Assert.Contains("no-store", ownerGet.Headers.CacheControl?.ToString());
            Assert.Equal(largeValidPng.Length, (await ownerGet.Content.ReadAsByteArrayAsync()).Length);
        }

        Assert.Equal(HttpStatusCode.NotFound, (await other.GetAsync($"/api/plans/{plan.Id}/thumbnail")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await anon.GetAsync($"/api/plans/{plan.Id}/thumbnail")).StatusCode);

        // Publish -> anonymous can fetch thumbnail
        await owner.PutAsync($"/api/plans/{plan.Id}/publish", null);
        using (var anonGet = await anon.GetAsync($"/api/plans/{plan.Id}/thumbnail"))
        {
            Assert.Equal(HttpStatusCode.OK, anonGet.StatusCode);
            Assert.Equal("image/png", anonGet.Content.Headers.ContentType?.MediaType);
        }

        // Replace with WebP -> new blob stored, old blob deleted
        var validWebp = CreateValidWebp();
        var replaceResp = await UploadThumbnailAsync(owner, plan.Id, validWebp, "thumb.webp", "image/webp");
        Assert.Equal(HttpStatusCode.OK, replaceResp.StatusCode);
        var replacedDto = await replaceResp.Content.ReadFromJsonAsync<PlanThumbnailDto>();
        Assert.NotNull(replacedDto);
        Assert.Equal("image/webp", replacedDto.ContentType);

        string secondStorageKey;
        await using (var context = await fixture.CreateContextAsync())
        {
            var stored = await context.Plans.SingleAsync(p => p.Id == plan.Id);
            secondStorageKey = stored.ThumbnailKey!;
            Assert.NotEqual(firstStorageKey, secondStorageKey);
            Assert.False(File.Exists(Path.Combine(fixture.ThumbnailRootPath, firstStorageKey)));
            Assert.True(File.Exists(Path.Combine(fixture.ThumbnailRootPath, secondStorageKey)));
        }

        // Delete thumbnail -> clears DB & deletes blob
        Assert.Equal(HttpStatusCode.NoContent, (await owner.DeleteAsync($"/api/plans/{plan.Id}/thumbnail")).StatusCode);
        Assert.False(File.Exists(Path.Combine(fixture.ThumbnailRootPath, secondStorageKey)));
        Assert.Equal(HttpStatusCode.NotFound, (await owner.GetAsync($"/api/plans/{plan.Id}/thumbnail")).StatusCode);

        // Upload JPEG, then delete entire plan -> blob also removed
        var validJpeg = CreateValidJpeg();
        Assert.Equal(HttpStatusCode.OK, (await UploadThumbnailAsync(owner, plan.Id, validJpeg, "cover.jpg", "image/jpeg")).StatusCode);
        string thirdStorageKey;
        await using (var context = await fixture.CreateContextAsync())
        {
            thirdStorageKey = (await context.Plans.SingleAsync(p => p.Id == plan.Id)).ThumbnailKey!;
            Assert.True(File.Exists(Path.Combine(fixture.ThumbnailRootPath, thirdStorageKey)));
        }

        Assert.Equal(HttpStatusCode.NoContent, (await owner.DeleteAsync($"/api/plans/{plan.Id}")).StatusCode);
        Assert.False(File.Exists(Path.Combine(fixture.ThumbnailRootPath, thirdStorageKey)));
    }

    private static byte[] CreateValidPng(int totalSize)
    {
        var bytes = new byte[Math.Max(totalSize, 8)];
        byte[] header = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
        header.CopyTo(bytes, 0);
        return bytes;
    }

    private static byte[] CreateValidJpeg() => [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46];

    private static byte[] CreateValidWebp() =>
    [
        0x52, 0x49, 0x46, 0x46,
        0x24, 0x00, 0x00, 0x00,
        0x57, 0x45, 0x42, 0x50,
        0x56, 0x50, 0x38, 0x20
    ];

    private static async Task<HttpResponseMessage> UploadThumbnailAsync(
        HttpClient client,
        Guid planId,
        byte[] bytes,
        string fileName,
        string contentType)
    {
        using var form = new MultipartFormDataContent();
        using var fileContent = new ByteArrayContent(bytes);
        fileContent.Headers.ContentType = MediaTypeHeaderValue.Parse(contentType);
        form.Add(fileContent, "file", fileName);
        return await client.PutAsync($"/api/plans/{planId}/thumbnail", form);
    }

    private static async Task<PlanDetailDto> CreatePlanAsync(HttpClient client)
    {
        var response = await client.PostAsync(
            "/api/plans",
            JsonContent.Create(
                new CreatePlanRequest
                {
                    StageId = "stage-a",
                    Title = "Community plan",
                    Content = new PlanDocumentDto
                    {
                        Version = 1,
                        Placements =
                        [
                            new PlanPlacementDto
                            {
                                Id = "p1",
                                OperatorId = "char_002_amiya",
                                Position = new PlanPositionDto { X = 0, Y = 0 },
                                Direction = CardinalDirection.Right,
                                DeploymentOrder = 1
                            }
                        ]
                    }
                },
                options: PlanDocumentJson.CreateOptions()));
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var detail = await response.Content.ReadFromJsonAsync<PlanDetailDto>(PlanDocumentJson.CreateOptions());
        Assert.NotNull(detail);
        return detail;
    }

    private static async Task<CommunityFixture> CreateFixtureAsync()
    {
        var thumbnailRoot = Path.Combine(Path.GetTempPath(), $"drdoctor-community-thumbs-{Guid.NewGuid():N}");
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
        builder.Services.Configure<ThumbnailStorageOptions>(options => options.RootPath = thumbnailRoot);
        builder.Services.AddSingleton<IPlanThumbnailStorage, LocalPlanThumbnailStorage>();
        builder.Services.ConfigureHttpJsonOptions(options =>
            PlanDocumentJson.Configure(options.SerializerOptions));

        var app = builder.Build();
        app.UseAuthentication();
        app.UseAuthorization();
        app.MapPlanEndpoints();
        app.MapStarEndpoints();
        app.MapCommentEndpoints();
        app.MapTagEndpoints();
        app.MapOperatorEndpoints();
        app.MapPlanThumbnailEndpoints();

        await using (var context = await app.Services
            .GetRequiredService<IDbContextFactory<ApplicationDbContext>>()
            .CreateDbContextAsync())
        {
            await context.Database.EnsureCreatedAsync();
            context.Users.AddRange(
                new ApplicationUser
                {
                    Id = OwnerId,
                    UserName = "owner-user",
                    NormalizedUserName = "OWNER-USER",
                    Email = "owner@example.test",
                    NormalizedEmail = "OWNER@EXAMPLE.TEST"
                },
                new ApplicationUser
                {
                    Id = OtherUserId,
                    UserName = "other-user",
                    NormalizedUserName = "OTHER-USER",
                    Email = "other@example.test",
                    NormalizedEmail = "OTHER@EXAMPLE.TEST"
                });
            context.Stages.Add(new Stage
            {
                StageId = "stage-a",
                Code = "1-1",
                Name = "Test stage",
                Category = "MAIN",
                Status = "complete",
                Data = JsonSerializer.SerializeToElement(new { map = new { grid = new[] { new[] { 0, 1 } } } }),
                ContentHash = "hash",
                SchemaVersion = 3,
                SourceRevision = "rev",
                UpdatedAt = DateTimeOffset.UtcNow
            });
            context.Operators.AddRange(
                new Operator
                {
                    Id = "char_002_amiya",
                    Name = "阿米娅",
                    Appellation = "Amiya",
                    Rarity = 5,
                    Profession = "CASTER",
                    SubProfessionId = "corecaster",
                    Position = "RANGED",
                    Tags = ["DPS"],
                    AvatarUrl = null,
                    Data = JsonSerializer.SerializeToElement(new
                    {
                        schema_version = 1,
                        operator_id = "char_002_amiya",
                        phases = new[] { new { phase_index = 0, max_level = 50 }, new { phase_index = 1, max_level = 70 } },
                        skills = Array.Empty<object>(),
                        assets = new { avatar_url = (string?)null }
                    }),
                    Status = "complete",
                    ContentHash = new string('a', 64),
                    SchemaVersion = 1,
                    SourceRevision = "rev",
                    UpdatedAt = DateTimeOffset.UtcNow
                },
                new Operator
                {
                    Id = "char_103_angel",
                    Name = "能天使",
                    Appellation = "Exusiai",
                    Rarity = 6,
                    Profession = "SNIPER",
                    SubProfessionId = "fastshot",
                    Position = "RANGED",
                    Tags = ["DPS"],
                    AvatarUrl = "https://example.test/angel.png",
                    Data = JsonSerializer.SerializeToElement(new { schema_version = 1, operator_id = "char_103_angel" }),
                    Status = "complete",
                    ContentHash = new string('b', 64),
                    SchemaVersion = 1,
                    SourceRevision = "rev",
                    UpdatedAt = DateTimeOffset.UtcNow
                });
            await context.SaveChangesAsync();
        }

        await app.StartAsync();
        return new CommunityFixture(app, thumbnailRoot);
    }

    private sealed class CommunityFixture(WebApplication app, string thumbnailRootPath) : IAsyncDisposable
    {
        public string ThumbnailRootPath { get; } = thumbnailRootPath;

        public HttpClient CreateClient(Guid? userId = null)
        {
            var client = app.GetTestClient();
            if (userId.HasValue)
            {
                client.DefaultRequestHeaders.Add("X-Test-User", userId.Value.ToString());
            }

            return client;
        }

        public Task<ApplicationDbContext> CreateContextAsync() =>
            app.Services
                .GetRequiredService<IDbContextFactory<ApplicationDbContext>>()
                .CreateDbContextAsync();

        public async ValueTask DisposeAsync()
        {
            await app.DisposeAsync();
            if (Directory.Exists(ThumbnailRootPath))
            {
                Directory.Delete(ThumbnailRootPath, recursive: true);
            }
        }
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
