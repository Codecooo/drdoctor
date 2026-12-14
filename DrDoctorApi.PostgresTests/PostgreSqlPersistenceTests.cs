using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Plans;
using Microsoft.EntityFrameworkCore;
using Testcontainers.PostgreSql;

namespace DrDoctorApi.PostgresTests;

public sealed class PostgreSqlPersistenceTests : IAsyncLifetime
{
    private readonly PostgreSqlContainer _postgres = new PostgreSqlBuilder("postgres:17-alpine")
        .WithDatabase("drdoctor_integration")
        .WithUsername("postgres")
        .WithPassword("postgres")
        .Build();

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

            context.Users.Add(new ApplicationUser
            {
                Id = ownerId,
                UserName = "integration-owner@example.test",
                NormalizedUserName = "INTEGRATION-OWNER@EXAMPLE.TEST",
                Email = "integration-owner@example.test",
                NormalizedEmail = "INTEGRATION-OWNER@EXAMPLE.TEST"
            });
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

    public async Task InitializeAsync()
    {
        await _postgres.StartAsync();
        await using var context = CreateContext();
        await context.Database.MigrateAsync();
    }

    public async Task DisposeAsync() => await _postgres.DisposeAsync();

    private ApplicationDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseNpgsql(_postgres.GetConnectionString())
            .Options;
        return new ApplicationDbContext(options);
    }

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

    private static PlanDocumentDto CreateDocument() => new()
    {
        Version = PlanDocumentValidator.SupportedVersion,
        Placements =
        [
            new PlanPlacementDto
            {
                Id = "placement-1",
                OperatorId = "operator-integration",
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
}
