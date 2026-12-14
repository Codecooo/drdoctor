using System.Security.Cryptography;
using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.GameData.Import;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging.Abstractions;

namespace DrDoctorApi.Tests;

public sealed class OperatorDataImporterTests
{
    [Fact]
    public async Task Imports_complete_and_partial_operators_and_preserves_full_jsonb_with_null_artwork()
    {
        await using var fixture = new OperatorImportFixture();
        var completeEntry = await fixture.AddOperatorAsync(
            "char_002_amiya",
            status: "complete",
            avatarUrl: null,
            skillIconUrl: null,
            rarity: 5,
            profession: "CASTER");
        var partialEntry = await fixture.AddOperatorAsync(
            "char_103_angel",
            status: "partial",
            avatarUrl: "https://raw.githubusercontent.com/HellaOrg/HellaAssets/abc/operator/avatars/char_103_angel.png",
            skillIconUrl: null,
            rarity: 6,
            profession: "SNIPER");
        var skippedEntry = new OperatorManifestItem("token_10000_silent_healrb", "skipped", null, null, ["skipped non-operator"]);
        var failedEntry = new OperatorManifestItem("token_10001_bad", "failed", null, null, ["invalid skillId"]);
        await fixture.WriteManifestAsync(
            entries: [completeEntry, partialEntry, skippedEntry, failedEntry],
            sourceRevision: null);

        var report = await fixture.OperatorImporter.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(2, report.Imported);
        Assert.Equal(0, report.Updated);
        Assert.Equal(0, report.Unchanged);
        Assert.Equal(1, report.Skipped);
        Assert.Equal(1, report.Failed);
        Assert.Null(report.SourceRevision);

        await using var context = fixture.CreateDbContext();
        var operators = await context.Operators.OrderBy(op => op.Id).ToListAsync();
        Assert.Equal(2, operators.Count);

        var amiya = operators[0];
        Assert.Equal("char_002_amiya", amiya.Id);
        Assert.Equal("Amiya", amiya.Appellation);
        Assert.Equal((short)5, amiya.Rarity);
        Assert.Equal("CASTER", amiya.Profession);
        Assert.Equal("corecaster", amiya.SubProfessionId);
        Assert.Equal("RANGED", amiya.Position);
        Assert.Equal(["DPS"], amiya.Tags);
        Assert.Null(amiya.AvatarUrl);
        Assert.Equal("complete", amiya.Status);
        Assert.Equal(1, amiya.SchemaVersion);
        Assert.Null(amiya.SourceRevision);
        Assert.Equal(2, amiya.Data.GetProperty("phases").GetArrayLength());
        var firstSkill = amiya.Data.GetProperty("skills")[0];
        Assert.Equal("skchr_amiya_2", firstSkill.GetProperty("skill_id").GetString());
        Assert.Equal(JsonValueKind.Null, firstSkill.GetProperty("icon_url").ValueKind);
        Assert.Equal(7, firstSkill.GetProperty("normal_ranks").GetArrayLength());
        Assert.Equal(3, firstSkill.GetProperty("mastery_ranks").GetArrayLength());
    }

    [Fact]
    public async Task Reimport_is_idempotent_changed_hash_updates_and_absent_operators_are_retained()
    {
        await using var fixture = new OperatorImportFixture();
        var first = await fixture.AddOperatorAsync("char_002_amiya", name: "Amiya v1");
        var second = await fixture.AddOperatorAsync("char_103_angel", name: "Exusiai");
        await fixture.WriteManifestAsync([first, second]);

        var firstReport = await fixture.OperatorImporter.ImportAsync(fixture.DirectoryPath);
        var secondReport = await fixture.OperatorImporter.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(2, firstReport.Imported);
        Assert.Equal(2, secondReport.Unchanged);
        Assert.Equal(0, secondReport.Updated);

        var updatedFirst = await fixture.AddOperatorAsync("char_002_amiya", name: "Amiya v2");
        await fixture.WriteManifestAsync([updatedFirst]);

        var thirdReport = await fixture.OperatorImporter.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(1, thirdReport.Updated);
        Assert.Equal(0, thirdReport.Failed);

        await using var context = fixture.CreateDbContext();
        var operators = await context.Operators.OrderBy(op => op.Id).ToListAsync();
        Assert.Equal(2, operators.Count);
        Assert.Equal("Amiya v2", operators[0].Name);
        Assert.Equal("Exusiai", operators[1].Name);
    }

    [Fact]
    public async Task Rejects_unsupported_operator_schema_version_and_unknown_status()
    {
        await using var fixture = new OperatorImportFixture();
        await fixture.WriteManifestAsync([], operatorSchemaVersion: 2);

        await Assert.ThrowsAsync<InvalidDataException>(
            () => fixture.OperatorImporter.ImportAsync(fixture.DirectoryPath));

        await fixture.WriteManifestAsync(
            [new OperatorManifestItem("char_002_amiya", "unknown_status", null, null, null)],
            operatorSchemaVersion: 1);

        await Assert.ThrowsAsync<InvalidDataException>(
            () => fixture.OperatorImporter.ImportAsync(fixture.DirectoryPath));
    }

    [Fact]
    public async Task Reports_sha_mismatch_missing_file_bad_json_unsafe_path_and_id_mismatch_without_stopping_valid_entries()
    {
        await using var fixture = new OperatorImportFixture();
        var shaMismatch = await fixture.AddOperatorAsync("op_sha_bad");
        shaMismatch = shaMismatch with { Sha256 = new string('f', 64) };

        var missingFile = new OperatorManifestItem("op_missing", "complete", "operators/op_missing.json", new string('a', 64), null);
        var unsafePath = new OperatorManifestItem("op_escape", "complete", "../escape.json", new string('b', 64), null);

        var badJsonBytes = "{ not valid json"u8.ToArray();
        await File.WriteAllBytesAsync(Path.Combine(fixture.DirectoryPath, "operators/op_bad_json.json"), badJsonBytes);
        var badJson = new OperatorManifestItem("op_bad_json", "complete", "operators/op_bad_json.json", ManifestHash(badJsonBytes), null);

        var mismatchedDoc = await fixture.AddOperatorAsync("op_doc_mismatch", documentOperatorId: "different_id");
        var mismatchedFilename = await fixture.AddOperatorAsync("op_other_file", fileOperatorId: "wrong_filename");
        var valid = await fixture.AddOperatorAsync("char_002_amiya");

        await fixture.WriteManifestAsync([
            shaMismatch,
            missingFile,
            unsafePath,
            badJson,
            mismatchedDoc,
            mismatchedFilename,
            valid
        ]);

        var report = await fixture.OperatorImporter.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(1, report.Imported);
        Assert.Equal(6, report.Failed);
        Assert.Contains(report.Failures, f => f.OperatorId == "op_sha_bad" && f.Reason.Contains("SHA-256"));
        Assert.Contains(report.Failures, f => f.OperatorId == "op_missing");
        Assert.Contains(report.Failures, f => f.OperatorId == "op_escape" && f.Reason.Contains("escapes"));
        Assert.Contains(report.Failures, f => f.OperatorId == "op_bad_json");
        Assert.Contains(report.Failures, f => f.OperatorId == "op_doc_mismatch" && f.Reason.Contains("does not match"));
        Assert.Contains(report.Failures, f => f.OperatorId == "op_other_file" && f.Reason.Contains("filename"));

        await using var context = fixture.CreateDbContext();
        var imported = await context.Operators.SingleAsync();
        Assert.Equal("char_002_amiya", imported.Id);
    }

    [Fact]
    public async Task Reconciler_backfills_plan_operators_and_preserves_existing_links_on_missing_catalog_operator()
    {
        await using var fixture = new OperatorImportFixture();
        var op1 = await fixture.AddOperatorAsync("char_002_amiya");
        var op2 = await fixture.AddOperatorAsync("char_103_angel");
        await fixture.WriteManifestAsync([op1, op2]);
        await fixture.OperatorImporter.ImportAsync(fixture.DirectoryPath);

        var validPlanId = Guid.NewGuid();
        var emptyPlanId = Guid.NewGuid();
        var brokenPlanId = Guid.NewGuid();

        await using (var context = fixture.CreateDbContext())
        {
            context.Stages.Add(new Stage
            {
                StageId = "stage-1",
                Status = "complete",
                Data = JsonSerializer.SerializeToElement(new { }),
                ContentHash = "hash",
                SchemaVersion = 3,
                SourceRevision = "rev",
                UpdatedAt = DateTimeOffset.UtcNow
            });

            context.Plans.AddRange(
                CreatePlan(validPlanId, "stage-1", new PlanDocumentDto
                {
                    Version = 1,
                    Placements =
                    [
                        new PlanPlacementDto
                        {
                            Id = "p1",
                            OperatorId = "char_103_angel",
                            DeploymentOrder = 2,
                            Direction = CardinalDirection.Right,
                            Position = new PlanPositionDto { X = 0, Y = 0 }
                        },
                        new PlanPlacementDto
                        {
                            Id = "p2",
                            OperatorId = "char_002_amiya",
                            DeploymentOrder = 1,
                            Direction = CardinalDirection.Left,
                            Position = new PlanPositionDto { X = 1, Y = 0 }
                        }
                    ]
                }),
                CreatePlan(emptyPlanId, "stage-1", new PlanDocumentDto
                {
                    Version = 1,
                    Placements = []
                }),
                CreatePlan(brokenPlanId, "stage-1", new PlanDocumentDto
                {
                    Version = 1,
                    Placements =
                    [
                        new PlanPlacementDto
                        {
                            Id = "p1",
                            OperatorId = "char_missing_999",
                            DeploymentOrder = 1,
                            Direction = CardinalDirection.Up,
                            Position = new PlanPositionDto { X = 0, Y = 0 }
                        }
                    ]
                }));

            // Seed a pre-existing link on brokenPlanId to verify it is NOT silently deleted on failure.
            context.PlanOperators.Add(new PlanOperator
            {
                PlanId = brokenPlanId,
                OperatorId = "char_002_amiya",
                FirstDeploymentOrder = 1
            });
            await context.SaveChangesAsync();
        }

        var firstReport = await fixture.Reconciler.ReconcileAsync();
        var secondReport = await fixture.Reconciler.ReconcileAsync();

        Assert.Equal(3, firstReport.PlansChecked);
        Assert.Equal(1, firstReport.PlansUpdated);
        Assert.Equal(1, firstReport.PlansUnchanged);
        Assert.Equal(1, firstReport.Failed);
        Assert.Equal(brokenPlanId, firstReport.Failures[0].PlanId);
        Assert.Contains("char_missing_999", firstReport.Failures[0].Reason);

        Assert.Equal(0, secondReport.PlansUpdated);
        Assert.Equal(2, secondReport.PlansUnchanged);
        Assert.Equal(1, secondReport.Failed);

        await using var verifyContext = fixture.CreateDbContext();
        var validLinks = await verifyContext.PlanOperators
            .Where(po => po.PlanId == validPlanId)
            .OrderBy(po => po.FirstDeploymentOrder)
            .ToListAsync();
        Assert.Equal(2, validLinks.Count);
        Assert.Equal("char_002_amiya", validLinks[0].OperatorId);
        Assert.Equal(1, validLinks[0].FirstDeploymentOrder);
        Assert.Equal("char_103_angel", validLinks[1].OperatorId);
        Assert.Equal(2, validLinks[1].FirstDeploymentOrder);

        Assert.Empty(await verifyContext.PlanOperators.Where(po => po.PlanId == emptyPlanId).ToListAsync());
        var preservedBrokenLink = await verifyContext.PlanOperators.SingleAsync(po => po.PlanId == brokenPlanId);
        Assert.Equal("char_002_amiya", preservedBrokenLink.OperatorId);
    }

    [Fact]
    public async Task Combined_importer_reports_stages_operators_reconciliation_and_fails_when_operators_missing()
    {
        await using var fixture = new OperatorImportFixture();
        var stageEntry = await fixture.AddStageAsync("main_01-01");
        var opEntry = await fixture.AddOperatorAsync("char_002_amiya");
        await fixture.WriteManifestAsync([opEntry], stages: [stageEntry]);

        var report = await fixture.GameImporter.ImportAsync(fixture.DirectoryPath);

        Assert.False(report.HasFailures);
        Assert.Equal(1, report.Stages.Imported);
        Assert.Equal(1, report.Operators.Imported);
        Assert.Equal(0, report.Reconciliation.PlansChecked);

        // Now write a manifest without operators section -> combined importer must fail clearly
        await File.WriteAllBytesAsync(
            Path.Combine(fixture.DirectoryPath, "manifest.json"),
            JsonSerializer.SerializeToUtf8Bytes(new
            {
                compiler_version = "0.1.0",
                schema_version = "3",
                source_revision = OperatorImportFixture.DefaultSourceRevision,
                stages = new[]
                {
                    new
                    {
                        diagnostics = Array.Empty<string>(),
                        output = stageEntry.Output,
                        sha256 = stageEntry.Sha256,
                        stage_id = stageEntry.StageId,
                        status = stageEntry.Status
                    }
                }
            }));

        await Assert.ThrowsAsync<InvalidDataException>(
            () => fixture.GameImporter.ImportAsync(fixture.DirectoryPath));
    }

    private static Plan CreatePlan(Guid id, string stageId, PlanDocumentDto doc) => new()
    {
        Id = id,
        UserId = Guid.NewGuid(),
        StageId = stageId,
        Title = "Reconcile test",
        Content = JsonSerializer.SerializeToElement(doc, PlanDocumentJson.CreateOptions()),
        ContentVersion = 1,
        CreatedAt = DateTimeOffset.UtcNow,
        UpdatedAt = DateTimeOffset.UtcNow
    };

    private static string ManifestHash(byte[] bytes) =>
        Convert.ToHexString(SHA256.HashData(bytes)).ToLowerInvariant();

    private sealed class OperatorImportFixture : IAsyncDisposable
    {
        public const string DefaultSourceRevision = "7e560050b03c34661db1d322d008733072352b2a";

        private readonly DbContextOptions<ApplicationDbContext> _options =
            new DbContextOptionsBuilder<ApplicationDbContext>()
                .UseInMemoryDatabase(Guid.NewGuid().ToString())
                .Options;

        public OperatorImportFixture()
        {
            DirectoryPath = Path.Combine(Path.GetTempPath(), $"drdoctor-op-import-{Guid.NewGuid():N}");
            Directory.CreateDirectory(Path.Combine(DirectoryPath, "operators"));
            Directory.CreateDirectory(Path.Combine(DirectoryPath, "stages"));

            var factory = new InMemoryContextFactory(_options);
            StageImporter = new StageDataImporter(factory, NullLogger<StageDataImporter>.Instance);
            OperatorImporter = new OperatorDataImporter(factory, NullLogger<OperatorDataImporter>.Instance);
            Reconciler = new PlanOperatorReconciler(factory, NullLogger<PlanOperatorReconciler>.Instance);
            GameImporter = new GameDataImporter(StageImporter, OperatorImporter, Reconciler);
        }

        public string DirectoryPath { get; }
        public StageDataImporter StageImporter { get; }
        public OperatorDataImporter OperatorImporter { get; }
        public PlanOperatorReconciler Reconciler { get; }
        public GameDataImporter GameImporter { get; }

        public ApplicationDbContext CreateDbContext() => new(_options);

        public async Task<OperatorManifestItem> AddOperatorAsync(
            string operatorId,
            string status = "complete",
            string name = "Amiya",
            short rarity = 5,
            string profession = "CASTER",
            string? avatarUrl = "https://raw.githubusercontent.com/HellaOrg/HellaAssets/abc/operator/avatars/char_002_amiya.png",
            string? skillIconUrl = "https://raw.githubusercontent.com/HellaOrg/HellaAssets/abc/operator/skills/skill_icon_skchr_amiya_2.png",
            string? documentOperatorId = null,
            string? fileOperatorId = null)
        {
            var filenameId = fileOperatorId ?? operatorId;
            var output = $"operators/{filenameId}.json";
            var payload = new
            {
                schema_version = 1,
                operator_id = documentOperatorId ?? operatorId,
                name,
                appellation = "Amiya",
                rarity,
                profession,
                sub_profession_id = "corecaster",
                position = "RANGED",
                tags = new[] { "DPS" },
                phases = new[]
                {
                    new { phase_index = 0, max_level = 50 },
                    new { phase_index = 1, max_level = 70 }
                },
                skills = new[]
                {
                    new
                    {
                        skill_index = 1,
                        skill_id = "skchr_amiya_2",
                        name = "Spirit Burst",
                        description = "Skill description",
                        unlock = new { phase = "PHASE_1", level = 1 },
                        normal_ranks = Enumerable.Range(1, 7).Select(r => new { rank_index = r, name = "Spirit Burst", description = "Desc" }),
                        mastery_ranks = Enumerable.Range(1, 3).Select(m => new { mastery_index = m, name = "Spirit Burst", description = "Desc", unlock = new { phase = "PHASE_2", level = 1 } }),
                        icon_url = skillIconUrl
                    }
                },
                assets = new
                {
                    avatar_url = avatarUrl
                }
            };
            var bytes = JsonSerializer.SerializeToUtf8Bytes(payload);
            await File.WriteAllBytesAsync(Path.Combine(DirectoryPath, output), bytes);
            return new OperatorManifestItem(
                operatorId,
                status,
                output,
                ManifestHash(bytes),
                null);
        }

        public async Task<StageManifestItem> AddStageAsync(string stageId)
        {
            var output = $"stages/{stageId}.json";
            var bytes = JsonSerializer.SerializeToUtf8Bytes(new
            {
                level = new { },
                map = new { },
                metadata = new
                {
                    code = "1-1",
                    id = stageId,
                    name = "Test Stage",
                    type = "MAIN"
                },
                schema_version = "3"
            });
            await File.WriteAllBytesAsync(Path.Combine(DirectoryPath, output), bytes);
            return new StageManifestItem(stageId, "complete", output, ManifestHash(bytes));
        }

        public async Task WriteManifestAsync(
            IReadOnlyList<OperatorManifestItem> entries,
            int operatorSchemaVersion = 1,
            string? sourceRevision = DefaultSourceRevision,
            IReadOnlyList<StageManifestItem>? stages = null)
        {
            var manifest = new
            {
                compiler_version = "0.1.0",
                schema_version = "3",
                operator_schema_version = operatorSchemaVersion,
                source_revision = sourceRevision,
                stages = (stages ?? []).Select(s => new
                {
                    diagnostics = Array.Empty<string>(),
                    output = s.Output,
                    sha256 = s.Sha256,
                    stage_id = s.StageId,
                    status = s.Status
                }),
                operators = entries.Select(e => new
                {
                    diagnostics = e.Diagnostics,
                    operator_id = e.OperatorId,
                    output = e.Output,
                    sha256 = e.Sha256,
                    status = e.Status
                })
            };
            await File.WriteAllBytesAsync(
                Path.Combine(DirectoryPath, "manifest.json"),
                JsonSerializer.SerializeToUtf8Bytes(manifest));
        }

        public ValueTask DisposeAsync()
        {
            Directory.Delete(DirectoryPath, recursive: true);
            return ValueTask.CompletedTask;
        }
    }

    private sealed record OperatorManifestItem(
        string OperatorId,
        string Status,
        string? Output,
        string? Sha256,
        string[]? Diagnostics);

    private sealed record StageManifestItem(
        string StageId,
        string Status,
        string Output,
        string Sha256);

    private sealed class InMemoryContextFactory(
        DbContextOptions<ApplicationDbContext> options)
        : IDbContextFactory<ApplicationDbContext>
    {
        public ApplicationDbContext CreateDbContext() => new(options);

        public Task<ApplicationDbContext> CreateDbContextAsync(
            CancellationToken cancellationToken = default) =>
            Task.FromResult(CreateDbContext());
    }
}
