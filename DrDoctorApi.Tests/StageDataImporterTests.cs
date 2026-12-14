using System.Security.Cryptography;
using System.Text.Json;
using DrDoctorApi.GameData.Import;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.Logging.Abstractions;

namespace DrDoctorApi.Tests;

public sealed class StageDataImporterTests
{
    [Fact]
    public async Task Imports_stage_metadata_and_preserves_the_complete_document()
    {
        await using var fixture = new ImportFixture();
        var entry = await fixture.AddStageAsync("main_16-02");
        await fixture.WriteManifestAsync(entry);

        var report = await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        Assert.True(report.Imported == 1, string.Join("; ", report.Failures.Select(failure => failure.Reason)));
        Assert.Equal(1, report.Imported);
        Assert.Equal(0, report.Failed);
        await using var context = fixture.CreateDbContext();
        var stage = await context.Stages.SingleAsync();
        Assert.Equal("main_16-02", stage.StageId);
        Assert.Equal("16-3", stage.Code);
        Assert.Equal("Stage name", stage.Name);
        Assert.Equal("MAIN", stage.Category);
        Assert.Equal("partial", stage.Status);
        Assert.Equal(3, stage.SchemaVersion);
        Assert.Equal(ImportFixture.SourceRevision, stage.SourceRevision);
        Assert.True(stage.Data.GetProperty("preserved_compiler_field").GetBoolean());
    }

    [Fact]
    public async Task Reimport_of_unchanged_manifest_is_idempotent()
    {
        await using var fixture = new ImportFixture();
        var entry = await fixture.AddStageAsync("main_16-02");
        await fixture.WriteManifestAsync(entry);

        var firstReport = await fixture.Importer.ImportAsync(fixture.DirectoryPath);
        var secondReport = await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        Assert.True(
            firstReport.Imported == 1,
            string.Join("; ", firstReport.Failures.Select(failure => failure.Reason)));
        Assert.True(
            secondReport.Unchanged == 1,
            string.Join("; ", secondReport.Failures.Select(failure => failure.Reason)));
        Assert.Equal(0, secondReport.Updated);
    }

    [Fact]
    public async Task Changed_content_hash_updates_existing_stage()
    {
        await using var fixture = new ImportFixture();
        var firstEntry = await fixture.AddStageAsync("main_16-02", code: "16-3");
        await fixture.WriteManifestAsync(firstEntry);
        await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        var changedEntry = await fixture.AddStageAsync("main_16-02", code: "16-4");
        await fixture.WriteManifestAsync(changedEntry);
        var report = await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(1, report.Updated);
        await using var context = fixture.CreateDbContext();
        var stage = await context.Stages.SingleAsync();
        Assert.Equal("16-4", stage.Code);
        Assert.True(stage.Data.GetProperty("preserved_compiler_field").GetBoolean());
    }

    [Fact]
    public async Task Rejects_unsupported_manifest_schema_before_importing()
    {
        await using var fixture = new ImportFixture();
        var entry = await fixture.AddStageAsync("main_16-02");
        await fixture.WriteManifestAsync([entry], schemaVersion: "4");

        await Assert.ThrowsAsync<InvalidDataException>(
            () => fixture.Importer.ImportAsync(fixture.DirectoryPath));

        await using var context = fixture.CreateDbContext();
        Assert.Empty(await context.Stages.ToListAsync());
    }

    [Fact]
    public async Task Rejects_unsupported_compiler_version_before_importing()
    {
        await using var fixture = new ImportFixture();
        await fixture.WriteManifestAsync([], compilerVersion: "0.2.0");

        await Assert.ThrowsAsync<InvalidDataException>(
            () => fixture.Importer.ImportAsync(fixture.DirectoryPath));
    }

    [Fact]
    public async Task Missing_stage_file_is_reported_without_replacing_existing_data()
    {
        await using var fixture = new ImportFixture();
        var validEntry = await fixture.AddStageAsync("main_16-02");
        await fixture.WriteManifestAsync(validEntry);
        await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        await fixture.WriteManifestAsync(
            new ManifestEntry(validEntry.StageId, validEntry.Status, "stages/missing.json", validEntry.Sha256));
        var report = await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(1, report.Failed);
        await using var context = fixture.CreateDbContext();
        var stage = await context.Stages.SingleAsync();
        Assert.Equal(validEntry.Sha256, stage.ContentHash);
        Assert.Equal("main_16-02", stage.Data.GetProperty("metadata").GetProperty("id").GetString());
    }

    [Fact]
    public async Task Malformed_stage_json_is_reported()
    {
        await using var fixture = new ImportFixture();
        var entry = await fixture.AddMalformedStageAsync("main_16-02");
        await fixture.WriteManifestAsync(entry);

        var report = await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(1, report.Failed);
        Assert.Contains("main_16-02", report.Failures[0].StageId);
    }

    [Fact]
    public async Task Imports_partial_stages_and_counts_skipped_stages_without_output()
    {
        await using var fixture = new ImportFixture();
        var partial = await fixture.AddStageAsync("main_16-02", status: "partial");
        var skipped = new ManifestEntry("story_only", "skipped", null, null);
        await fixture.WriteManifestAsync(partial, skipped);

        var report = await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(1, report.Imported);
        Assert.Equal(1, report.Skipped);
        Assert.Equal(0, report.Failed);
        await using var context = fixture.CreateDbContext();
        Assert.Equal("partial", (await context.Stages.SingleAsync()).Status);
    }

    [Fact]
    public async Task Failure_of_one_stage_does_not_prevent_other_stage_imports()
    {
        await using var fixture = new ImportFixture();
        var malformed = await fixture.AddMalformedStageAsync("bad_stage");
        var valid = await fixture.AddStageAsync("good_stage");
        await fixture.WriteManifestAsync(malformed, valid);

        var report = await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(1, report.Imported);
        Assert.Equal(1, report.Failed);
        await using var context = fixture.CreateDbContext();
        Assert.Equal("good_stage", (await context.Stages.SingleAsync()).StageId);
    }

    [Fact]
    public async Task Rejects_output_paths_that_escape_the_input_directory()
    {
        await using var fixture = new ImportFixture();
        await fixture.WriteManifestAsync(
            new ManifestEntry("outside", "complete", "../outside.json", new string('a', 64)));

        var report = await fixture.Importer.ImportAsync(fixture.DirectoryPath);

        Assert.Equal(1, report.Failed);
        Assert.Contains("escapes", report.Failures[0].Reason);
    }

    private sealed class ImportFixture : IAsyncDisposable
    {
        private readonly DbContextOptions<ApplicationDbContext> _options =
            new DbContextOptionsBuilder<ApplicationDbContext>()
                .UseInMemoryDatabase(Guid.NewGuid().ToString())
                .Options;

        public const string SourceRevision = "7e560050b03c34661db1d322d008733072352b2a";

        public ImportFixture()
        {
            DirectoryPath = Path.Combine(Path.GetTempPath(), $"drdoctor-import-{Guid.NewGuid():N}");
            Directory.CreateDirectory(Path.Combine(DirectoryPath, "stages"));
            Importer = new StageDataImporter(
                new InMemoryContextFactory(_options),
                NullLogger<StageDataImporter>.Instance);
        }

        public string DirectoryPath { get; }

        public StageDataImporter Importer { get; }

        public ApplicationDbContext CreateDbContext() => new(_options);

        public async Task<ManifestEntry> AddStageAsync(
            string stageId,
            string status = "partial",
            string code = "16-3")
        {
            var output = $"stages/{stageId}.json";
            var bytes = JsonSerializer.SerializeToUtf8Bytes(new
            {
                level = new { },
                map = new { },
                metadata = new
                {
                    code,
                    id = stageId,
                    name = "Stage name",
                    type = "MAIN"
                },
                preserved_compiler_field = true,
                schema_version = "3"
            });
            await File.WriteAllBytesAsync(Path.Combine(DirectoryPath, output), bytes);
            return new ManifestEntry(
                stageId,
                status,
                output,
                Convert.ToHexString(SHA256.HashData(bytes)).ToLowerInvariant());
        }

        public async Task<ManifestEntry> AddMalformedStageAsync(string stageId)
        {
            var output = $"stages/{stageId}.json";
            var bytes = "{ invalid json"u8.ToArray();
            await File.WriteAllBytesAsync(Path.Combine(DirectoryPath, output), bytes);
            return new ManifestEntry(
                stageId,
                "partial",
                output,
                Convert.ToHexString(SHA256.HashData(bytes)).ToLowerInvariant());
        }

        public async Task WriteManifestAsync(
            params ManifestEntry[] entries) =>
            await WriteManifestAsync(entries, "3");

        public async Task WriteManifestAsync(
            IReadOnlyList<ManifestEntry> entries,
            string schemaVersion = "3",
            string compilerVersion = "0.1.0")
        {
            var manifest = new
            {
                compiler_version = compilerVersion,
                schema_version = schemaVersion,
                source_revision = SourceRevision,
                stages = entries.Select(entry => new
                {
                    diagnostics = Array.Empty<string>(),
                    output = entry.Output,
                    sha256 = entry.Sha256,
                    stage_id = entry.StageId,
                    status = entry.Status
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

    private sealed record ManifestEntry(string StageId, string Status, string? Output, string? Sha256);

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
