using System.Net;
using System.Net.Http.Json;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text.Encodings.Web;
using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Endpoints;
using DrDoctorApi.GameData.Import;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Plans;
using DrDoctorApi.Storage;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Hosting.Server;
using Microsoft.AspNetCore.Hosting.Server.Features;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;
using Npgsql;
using Testcontainers.PostgreSql;

namespace DrDoctorApi.PostgresTests;

public sealed class PostgreSqlPersistenceTests : IAsyncLifetime
{
    private readonly string? _externalConnectionString =
        Environment.GetEnvironmentVariable("DRDOCTOR_TEST_POSTGRES_CONNECTION");

    private PostgreSqlContainer? _postgres;
    private string _connectionString = string.Empty;

    [Fact]
    public async Task Migrations_jsonb_round_trip_and_relational_delete_behaviors_work()
    {
        var stageId = $"integration-{Guid.NewGuid():N}";
        var parentId = Guid.NewGuid();
        var forkId = Guid.NewGuid();
        await using (var context = CreateContext())
        {
            var ownerId = Guid.NewGuid();
            var now = DateTimeOffset.UtcNow;

            context.Users.Add(CreateUser(ownerId, "integration-owner@example.test"));
            context.Stages.Add(CreateStage(stageId));
            context.Plans.AddRange(
                CreatePlan(parentId, ownerId, stageId, now),
                CreatePlan(forkId, ownerId, stageId, now, parentId));
            await context.SaveChangesAsync();

            var storedStage = await context.Stages
                .AsNoTracking()
                .SingleAsync(stage => stage.StageId == stageId);
            Assert.Equal(
                2,
                storedStage.Data.GetProperty("map").GetProperty("grid").GetArrayLength());

            var storedPlan = await context.Plans
                .AsNoTracking()
                .SingleAsync(plan => plan.Id == forkId);
            var document = storedPlan.Content.Deserialize<PlanDocumentDto>(
                PlanDocumentJson.CreateOptions());
            Assert.NotNull(document);
            Assert.Equal(PlanDocumentValidator.SupportedVersion, document.Version);
            var placement = Assert.Single(document.Placements!);
            Assert.Equal(CardinalDirection.Right, placement!.Direction);
            Assert.Equal(OperatorPromotion.E2, placement.Recommendation!.Promotion);
            Assert.Equal(parentId, storedPlan.ParentPlanId);

            // Verify curated tag seed exists after migration
            var tagCount = await context.Tags.CountAsync();
            Assert.Equal(10, tagCount);
        }

        await using (var context = CreateContext())
        {
            var deletedParents = await context.Plans
                .Where(plan => plan.Id == parentId)
                .ExecuteDeleteAsync();
            Assert.Equal(1, deletedParents);
        }

        await using (var context = CreateContext())
        {
            var fork = await context.Plans.SingleAsync(plan => plan.Id == forkId);
            Assert.Null(fork.ParentPlanId);

            var stage = await context.Stages.SingleAsync(item => item.StageId == fork.StageId);
            context.Stages.Remove(stage);
            await Assert.ThrowsAsync<DbUpdateException>(() => context.SaveChangesAsync());
        }
    }

    [Fact]
    public async Task Upgrading_from_previous_migration_preserves_data_and_reconciler_backfills_plan_operators()
    {
        var upgradeDbName = $"drdoctor_upgrade_{Guid.NewGuid():N}";
        var upgradeConnStr = await CreateDatabaseAsync(upgradeDbName);

        try
        {
            var upgradeOptions = new DbContextOptionsBuilder<ApplicationDbContext>()
                .UseNpgsql(upgradeConnStr)
                .Options;

            var existingUserId = Guid.NewGuid();
            var existingPlanId = Guid.NewGuid();
            var existingStageId = "upgrade-stage-01";

            // Apply only migrations up to AddPlanVideoUrl
            await using (var context = new ApplicationDbContext(upgradeOptions))
            {
                var migrator = context.GetService<IMigrator>();
                await migrator.MigrateAsync("20261214053755_AddPlanVideoUrl");

                // Insert legacy records directly against the pre-upgrade schema
                await context.Database.ExecuteSqlAsync($"""
                    INSERT INTO "AspNetUsers" ("Id", "UserName", "NormalizedUserName", "Email", "NormalizedEmail", "EmailConfirmed", "PhoneNumberConfirmed", "TwoFactorEnabled", "LockoutEnabled", "AccessFailedCount")
                    VALUES ({existingUserId}, 'upgrade-user@example.test', 'UPGRADE-USER@EXAMPLE.TEST', 'upgrade-user@example.test', 'UPGRADE-USER@EXAMPLE.TEST', false, false, false, false, 0)
                    """);
                var stageDataJson = """{"map":{"grid":[[0,1],[2,3]]}}""";
                await context.Database.ExecuteSqlAsync($"""
                    INSERT INTO "Stages" ("StageId", "Code", "Name", "Category", "Status", "Data", "ContentHash", "SchemaVersion", "SourceRevision", "UpdatedAt")
                    VALUES ({existingStageId}, '1-1', 'Upgrade Stage', 'MAIN', 'complete', {stageDataJson}::jsonb, 'hash1', 3, 'rev1', NOW())
                    """);
                var contentJson = JsonSerializer.Serialize(CreateDocument("char_002_amiya"), PlanDocumentJson.CreateOptions());
                await context.Database.ExecuteSqlAsync($"""
                    INSERT INTO "Plans" ("Id", "UserId", "StageId", "Title", "VideoUrl", "Visibility", "Content", "ContentVersion", "CreatedAt", "UpdatedAt", "PublishedAt")
                    VALUES ({existingPlanId}, {existingUserId}, {existingStageId}, 'Legacy Plan', 'https://example.test/legacy', 'Public', {contentJson}::jsonb, 1, NOW(), NOW(), NOW())
                    """);
            }

            // Migrate forward to latest schema
            await using (var context = new ApplicationDbContext(upgradeOptions))
            {
                await context.Database.MigrateAsync();

                var preservedPlan = await context.Plans.AsNoTracking().SingleAsync(p => p.Id == existingPlanId);
                Assert.Equal("Legacy Plan", preservedPlan.Title);
                Assert.Equal("https://example.test/legacy", preservedPlan.VideoUrl);
                Assert.Null(preservedPlan.ThumbnailKey);
                Assert.Equal(10, await context.Tags.CountAsync());
            }

            // Import operator via OperatorDataImporter and reconcile legacy plan
            var tempDir = Path.Combine(Path.GetTempPath(), $"drdoctor-pg-import-{Guid.NewGuid():N}");
            try
            {
                Directory.CreateDirectory(Path.Combine(tempDir, "operators"));
                var opBytes = JsonSerializer.SerializeToUtf8Bytes(new
                {
                    schema_version = 1,
                    operator_id = "char_002_amiya",
                    name = "阿米娅",
                    appellation = "Amiya",
                    rarity = 5,
                    profession = "CASTER",
                    sub_profession_id = "corecaster",
                    position = "RANGED",
                    tags = new[] { "DPS" },
                    phases = new[] { new { phase_index = 0, max_level = 50 } },
                    skills = Array.Empty<object>(),
                    assets = new { avatar_url = (string?)null }
                });
                await File.WriteAllBytesAsync(Path.Combine(tempDir, "operators/char_002_amiya.json"), opBytes);
                var opHash = Convert.ToHexString(SHA256.HashData(opBytes)).ToLowerInvariant();
                await File.WriteAllBytesAsync(
                    Path.Combine(tempDir, "manifest.json"),
                    JsonSerializer.SerializeToUtf8Bytes(new
                    {
                        compiler_version = "0.1.0",
                        schema_version = "3",
                        operator_schema_version = 1,
                        source_revision = "pg-test-rev",
                        stages = Array.Empty<object>(),
                        operators = new[]
                        {
                            new
                            {
                                diagnostics = (string[]?)null,
                                operator_id = "char_002_amiya",
                                output = "operators/char_002_amiya.json",
                                sha256 = opHash,
                                status = "complete"
                            }
                        }
                    }));

                var factory = new SimpleDbContextFactory(upgradeOptions);
                var opImporter = new OperatorDataImporter(factory, NullLogger<OperatorDataImporter>.Instance);
                var reconciler = new PlanOperatorReconciler(factory, NullLogger<PlanOperatorReconciler>.Instance);

                var opReport = await opImporter.ImportAsync(tempDir);
                Assert.Equal(1, opReport.Imported);
                Assert.Equal(0, opReport.Failed);

                var recReport = await reconciler.ReconcileAsync();
                Assert.Equal(1, recReport.PlansChecked);
                Assert.Equal(1, recReport.PlansUpdated);
                Assert.Equal(0, recReport.Failed);

                await using var verifyContext = new ApplicationDbContext(upgradeOptions);
                var link = await verifyContext.PlanOperators.SingleAsync(po => po.PlanId == existingPlanId);
                Assert.Equal("char_002_amiya", link.OperatorId);
                Assert.Equal(1, link.FirstDeploymentOrder);
            }
            finally
            {
                if (Directory.Exists(tempDir))
                {
                    Directory.Delete(tempDir, recursive: true);
                }
            }
        }
        finally
        {
            await DropDatabaseAsync(upgradeDbName);
        }
    }

    [Fact]
    public async Task Foreign_key_delete_behaviors_and_cascade_paths_work_in_postgresql()
    {
        var userId = Guid.NewGuid();
        var otherUserId = Guid.NewGuid();
        var stageId = $"fk-stage-{Guid.NewGuid():N}";
        var operatorId = $"fk_op_{Guid.NewGuid():N}";
        var tagId = CuratedTagSeed.InitialTags[0].Id;
        var planId = Guid.NewGuid();
        var commentId = Guid.NewGuid();

        await using (var context = CreateContext())
        {
            context.Users.AddRange(
                CreateUser(userId, $"fk-owner-{userId:N}@example.test"),
                CreateUser(otherUserId, $"fk-other-{otherUserId:N}@example.test"));
            context.Stages.Add(CreateStage(stageId));
            context.Operators.Add(CreateOperator(operatorId));
            var plan = CreatePlan(planId, userId, stageId, DateTimeOffset.UtcNow);
            plan.Visibility = PlanVisibility.Public;
            context.Plans.Add(plan);
            context.PlanOperators.Add(new PlanOperator { PlanId = planId, OperatorId = operatorId, FirstDeploymentOrder = 1 });
            context.PlanTags.Add(new PlanTag { PlanId = planId, TagId = tagId });
            context.PlanStars.Add(new PlanStar { PlanId = planId, UserId = otherUserId, CreatedAt = DateTimeOffset.UtcNow });
            context.PlanComments.Add(new PlanComment
            {
                Id = commentId,
                PlanId = planId,
                UserId = otherUserId,
                Content = "Nice clear!",
                CreatedAt = DateTimeOffset.UtcNow
            });
            await context.SaveChangesAsync();
        }

        // Operator delete restricted while referenced
        await using (var context = CreateContext())
        {
            var op = await context.Operators.SingleAsync(o => o.Id == operatorId);
            context.Operators.Remove(op);
            await Assert.ThrowsAsync<DbUpdateException>(() => context.SaveChangesAsync());
        }

        // Tag delete restricted while referenced
        await using (var context = CreateContext())
        {
            var tag = await context.Tags.SingleAsync(t => t.Id == tagId);
            context.Tags.Remove(tag);
            await Assert.ThrowsAsync<DbUpdateException>(() => context.SaveChangesAsync());
        }

        // Deleting user who authored star/comment cleans up cleanly, and deleting plan cascades remaining dependents
        await using (var context = CreateContext())
        {
            var otherUser = await context.Users.SingleAsync(u => u.Id == otherUserId);
            context.Users.Remove(otherUser);
            await context.SaveChangesAsync();

            Assert.False(await context.PlanStars.AnyAsync(s => s.PlanId == planId && s.UserId == otherUserId));
            Assert.False(await context.PlanComments.AnyAsync(c => c.Id == commentId));

            var owner = await context.Users.SingleAsync(u => u.Id == userId);
            context.Users.Remove(owner);
            await context.SaveChangesAsync();

            Assert.False(await context.Plans.AnyAsync(p => p.Id == planId));
            Assert.False(await context.PlanOperators.AnyAsync(po => po.PlanId == planId));
            Assert.False(await context.PlanTags.AnyAsync(pt => pt.PlanId == planId));
            // Operator and Tag remain intact
            Assert.True(await context.Operators.AnyAsync(o => o.Id == operatorId));
            Assert.True(await context.Tags.AnyAsync(t => t.Id == tagId));
        }
    }

    [Fact]
    public async Task Concurrent_star_requests_and_popular_filter_queries_work_against_real_postgresql()
    {
        var userA = Guid.NewGuid();
        var userB = Guid.NewGuid();
        var stageId = $"pg-http-{Guid.NewGuid():N}";
        var operatorId = $"pg_op_{Guid.NewGuid():N}";
        var thumbRoot = Path.Combine(Path.GetTempPath(), $"drdoctor-pg-thumbs-{Guid.NewGuid():N}");

        var builder = WebApplication.CreateBuilder();
        builder.WebHost.UseKestrel().UseUrls("http://127.0.0.1:0");
        builder.Services.AddDbContextFactory<ApplicationDbContext>(options =>
            options.UseNpgsql(_connectionString));
        builder.Services
            .AddAuthentication(PgTestAuthHandler.SchemeName)
            .AddScheme<AuthenticationSchemeOptions, PgTestAuthHandler>(PgTestAuthHandler.SchemeName, _ => { });
        builder.Services.AddAuthorization();
        builder.Services.Configure<ThumbnailStorageOptions>(options => options.RootPath = thumbRoot);
        builder.Services.AddSingleton<IPlanThumbnailStorage, LocalPlanThumbnailStorage>();
        builder.Services.ConfigureHttpJsonOptions(options =>
            PlanDocumentJson.Configure(options.SerializerOptions));

        await using var app = builder.Build();
        app.UseAuthentication();
        app.UseAuthorization();
        app.MapPlanEndpoints();
        app.MapStarEndpoints();
        app.MapCommentEndpoints();
        app.MapTagEndpoints();
        app.MapOperatorEndpoints();
        app.MapPlanThumbnailEndpoints();

        await using (var context = CreateContext())
        {
            context.Users.AddRange(
                CreateUser(userA, $"pg-a-{userA:N}@example.test"),
                CreateUser(userB, $"pg-b-{userB:N}@example.test"));
            context.Stages.Add(CreateStage(stageId));
            context.Operators.Add(CreateOperator(operatorId));
            await context.SaveChangesAsync();
        }

        await app.StartAsync();
        try
        {
            var baseUrl = app.Services
                .GetRequiredService<IServer>()
                .Features.Get<IServerAddressesFeature>()!
                .Addresses.First();

            using var clientA = new HttpClient { BaseAddress = new Uri(baseUrl) };
            clientA.DefaultRequestHeaders.Add("X-Test-User", userA.ToString());
            using var clientB = new HttpClient { BaseAddress = new Uri(baseUrl) };
            clientB.DefaultRequestHeaders.Add("X-Test-User", userB.ToString());

            var afkTag = CuratedTagSeed.InitialTags.Single(t => t.Slug == "afk").Id;
            var createResp = await clientA.PostAsync(
                "/api/plans",
                JsonContent.Create(
                    new CreatePlanRequest
                    {
                        StageId = stageId,
                        Title = "PG Concurrency Plan",
                        Content = CreateDocument(operatorId),
                        TagIds = [afkTag]
                    },
                    options: PlanDocumentJson.CreateOptions()));
            Assert.Equal(HttpStatusCode.Created, createResp.StatusCode);
            var created = await createResp.Content.ReadFromJsonAsync<PlanDetailDto>(PlanDocumentJson.CreateOptions());
            Assert.NotNull(created);

            await clientA.PutAsync($"/api/plans/{created.Id}/publish", null);

            // Fire 10 concurrent PUT /star requests from userB
            var starTasks = Enumerable.Range(0, 10)
                .Select(_ => clientB.PutAsync($"/api/plans/{created.Id}/star", null))
                .ToArray();
            var responses = await Task.WhenAll(starTasks);
            Assert.All(responses, r => Assert.Equal(HttpStatusCode.OK, r.StatusCode));

            await using (var context = CreateContext())
            {
                var count = await context.PlanStars.CountAsync(s => s.PlanId == created.Id && s.UserId == userB);
                Assert.Equal(1, count);
            }

            // Verify Npgsql translation of public discovery query with stageId, tag, operatorId, sort=popular
            var listResp = await clientB.GetAsync(
                $"/api/plans/public?stageId={stageId}&tag=afk&operatorId={operatorId}&sort=popular");
            Assert.Equal(HttpStatusCode.OK, listResp.StatusCode);
            var list = await listResp.Content.ReadFromJsonAsync<PlanListResponseDto>(PlanDocumentJson.CreateOptions());
            Assert.NotNull(list);
            var item = Assert.Single(list.Items);
            Assert.Equal(created.Id, item.Id);
            Assert.Equal(1, item.StarCount);
            Assert.True(item.IsStarred);
            Assert.Single(item.Operators);
            Assert.Single(item.Tags);
        }
        finally
        {
            await app.StopAsync();
            if (Directory.Exists(thumbRoot))
            {
                Directory.Delete(thumbRoot, recursive: true);
            }
        }
    }

    public async Task InitializeAsync()
    {
        if (!string.IsNullOrWhiteSpace(_externalConnectionString))
        {
            _connectionString = _externalConnectionString;
        }
        else
        {
            _postgres = new PostgreSqlBuilder("postgres:17-alpine")
                .WithDatabase("drdoctor_integration")
                .WithUsername("postgres")
                .WithPassword("postgres")
                .Build();
            await _postgres.StartAsync();
            _connectionString = _postgres.GetConnectionString();
        }

        await using var context = CreateContext();
        await context.Database.MigrateAsync();
    }

    public async Task DisposeAsync()
    {
        if (_postgres is not null)
        {
            await _postgres.DisposeAsync();
        }
    }

    private ApplicationDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseNpgsql(_connectionString)
            .Options;
        return new ApplicationDbContext(options);
    }

    private async Task<string> CreateDatabaseAsync(string databaseName)
    {
        var builder = new NpgsqlConnectionStringBuilder(_connectionString);
        var adminBuilder = new NpgsqlConnectionStringBuilder(_connectionString) { Database = "postgres" };
        await using (var conn = new NpgsqlConnection(adminBuilder.ConnectionString))
        {
            await conn.OpenAsync();
            await using var cmd = conn.CreateCommand();
            cmd.CommandText = $"CREATE DATABASE \"{databaseName}\"";
            await cmd.ExecuteNonQueryAsync();
        }

        builder.Database = databaseName;
        return builder.ConnectionString;
    }

    private async Task DropDatabaseAsync(string databaseName)
    {
        var adminBuilder = new NpgsqlConnectionStringBuilder(_connectionString) { Database = "postgres" };
        await using var conn = new NpgsqlConnection(adminBuilder.ConnectionString);
        await conn.OpenAsync();
        await using var terminate = conn.CreateCommand();
        terminate.CommandText = $"""
            SELECT pg_terminate_backend(pid)
            FROM pg_stat_activity
            WHERE datname = '{databaseName}' AND pid <> pg_backend_pid();
            """;
        await terminate.ExecuteNonQueryAsync();
        await using var drop = conn.CreateCommand();
        drop.CommandText = $"DROP DATABASE IF EXISTS \"{databaseName}\"";
        await drop.ExecuteNonQueryAsync();
    }

    private static ApplicationUser CreateUser(Guid id, string email) => new()
    {
        Id = id,
        UserName = email,
        NormalizedUserName = email.ToUpperInvariant(),
        Email = email,
        NormalizedEmail = email.ToUpperInvariant()
    };

    private static Operator CreateOperator(string id) => new()
    {
        Id = id,
        Name = "Test Op",
        Appellation = "Test Op",
        Rarity = 6,
        Profession = "CASTER",
        SubProfessionId = "corecaster",
        Position = "RANGED",
        Tags = ["DPS"],
        AvatarUrl = null,
        Data = JsonSerializer.SerializeToElement(new { operator_id = id, schema_version = 1 }),
        Status = "complete",
        ContentHash = new string('a', 64),
        SchemaVersion = 1,
        SourceRevision = "integration-test",
        UpdatedAt = DateTimeOffset.UtcNow
    };

    private static Stage CreateStage(string stageId) => new()
    {
        StageId = stageId,
        Code = "1-1",
        Name = "PostgreSQL integration stage",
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
        ContentHash = Guid.NewGuid().ToString("N"),
        SchemaVersion = 3,
        SourceRevision = "integration-test",
        UpdatedAt = DateTimeOffset.UtcNow
    };

    private static Plan CreatePlan(
        Guid id,
        Guid ownerId,
        string stageId,
        DateTimeOffset now,
        Guid? parentPlanId = null) => new()
    {
        Id = id,
        UserId = ownerId,
        StageId = stageId,
        ParentPlanId = parentPlanId,
        Title = "Integration plan",
        Visibility = PlanVisibility.Private,
        Content = JsonSerializer.SerializeToElement(
            CreateDocument(),
            PlanDocumentJson.CreateOptions()),
        ContentVersion = PlanDocumentValidator.SupportedVersion,
        CreatedAt = now,
        UpdatedAt = now
    };

    private static PlanDocumentDto CreateDocument(string operatorId = "operator-integration") => new()
    {
        Version = PlanDocumentValidator.SupportedVersion,
        Placements =
        [
            new PlanPlacementDto
            {
                Id = "placement-1",
                OperatorId = operatorId,
                Position = new PlanPositionDto { X = 1, Y = 1 },
                Direction = CardinalDirection.Right,
                DeploymentOrder = 1,
                Recommendation = new OperatorRecommendationDto
                {
                    Promotion = OperatorPromotion.E2,
                    Level = 60,
                    SkillIndex = 2,
                    SkillLevel = 7,
                    Mastery = 3
                }
            }
        ]
    };

    private sealed class SimpleDbContextFactory(DbContextOptions<ApplicationDbContext> options)
        : IDbContextFactory<ApplicationDbContext>
    {
        public ApplicationDbContext CreateDbContext() => new(options);

        public Task<ApplicationDbContext> CreateDbContextAsync(CancellationToken cancellationToken = default) =>
            Task.FromResult(CreateDbContext());
    }

    private sealed class PgTestAuthHandler(
        IOptionsMonitor<AuthenticationSchemeOptions> options,
        ILoggerFactory logger,
        UrlEncoder encoder)
        : AuthenticationHandler<AuthenticationSchemeOptions>(options, logger, encoder)
    {
        public const string SchemeName = "PgTest";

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
                new Claim(ClaimTypes.Name, "PG Test User")
            };
            var identity = new ClaimsIdentity(claims, Scheme.Name);
            var principal = new ClaimsPrincipal(identity);
            var ticket = new AuthenticationTicket(principal, Scheme.Name);
            return Task.FromResult(AuthenticateResult.Success(ticket));
        }
    }
}
