using System.Data.Common;
using System.Security.Cryptography;
using System.Text.Json;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.GameData.Import;

public sealed class StageDataImporter(
    IDbContextFactory<ApplicationDbContext> dbContextFactory,
    ILogger<StageDataImporter> logger)
{
    private const string SupportedCompilerVersion = "0.1.0";
    private const string SupportedSchemaVersion = "3";
    private const int SupportedSchemaVersionNumber = 3;

    public async Task<StageImportReport> ImportAsync(
        string inputDirectory,
        CancellationToken cancellationToken = default)
    {
        var rootPath = Path.GetFullPath(inputDirectory);
        var manifestPath = Path.Combine(rootPath, "manifest.json");
        var manifestBytes = await File.ReadAllBytesAsync(manifestPath, cancellationToken);
        using var manifestDocument = JsonDocument.Parse(manifestBytes);
        var manifest = ParseManifest(manifestDocument.RootElement);

        await using (var context = await dbContextFactory.CreateDbContextAsync(cancellationToken))
        {
            if (!await context.Database.CanConnectAsync(cancellationToken))
            {
                throw new InvalidOperationException(
                    "Could not connect to the configured PostgreSQL database.");
            }
        }

        var imported = 0;
        var updated = 0;
        var unchanged = 0;
        var skipped = 0;
        var failures = new List<StageImportFailure>();

        foreach (var entry in manifest.Entries)
        {
            cancellationToken.ThrowIfCancellationRequested();

            if (entry.Status == "skipped")
            {
                skipped++;
                continue;
            }

            try
            {
                var outputPath = ResolveOutputPath(rootPath, entry.Output!);
                var stageBytes = await File.ReadAllBytesAsync(outputPath, cancellationToken);
                var contentHash = Convert.ToHexString(SHA256.HashData(stageBytes)).ToLowerInvariant();
                if (!string.Equals(contentHash, entry.Sha256, StringComparison.OrdinalIgnoreCase))
                {
                    throw new InvalidDataException("Stage file SHA-256 does not match the manifest.");
                }

                using var stageDocument = JsonDocument.Parse(stageBytes);
                var metadata = ParseStageMetadata(stageDocument.RootElement, entry.StageId);
                await using var context = await dbContextFactory.CreateDbContextAsync(cancellationToken);
                var existing = await context.Stages.SingleOrDefaultAsync(
                    stage => stage.StageId == entry.StageId,
                    cancellationToken);

                if (existing is not null &&
                    existing.ContentHash == contentHash &&
                    existing.Status == entry.Status &&
                    existing.SchemaVersion == SupportedSchemaVersionNumber &&
                    existing.SourceRevision == manifest.SourceRevision &&
                    existing.Code == metadata.Code &&
                    existing.Name == metadata.Name &&
                    existing.Category == metadata.Category)
                {
                    unchanged++;
                    continue;
                }

                var now = DateTimeOffset.UtcNow;
                var stage = existing ?? new Stage
                {
                    StageId = entry.StageId,
                    Status = entry.Status,
                    ContentHash = contentHash,
                    SchemaVersion = SupportedSchemaVersionNumber,
                    SourceRevision = manifest.SourceRevision,
                    UpdatedAt = now,
                    Data = stageDocument.RootElement.Clone()
                };

                stage.Code = metadata.Code;
                stage.Name = metadata.Name;
                stage.Category = metadata.Category;

                if (existing is null)
                {
                    context.Stages.Add(stage);
                }
                else
                {
                    stage.Status = entry.Status;
                    stage.ContentHash = contentHash;
                    stage.SchemaVersion = SupportedSchemaVersionNumber;
                    stage.SourceRevision = manifest.SourceRevision;
                    stage.Data = stageDocument.RootElement.Clone();
                    stage.UpdatedAt = now;
                }

                await context.SaveChangesAsync(cancellationToken);
                if (existing is null)
                {
                    imported++;
                }
                else
                {
                    updated++;
                }
            }
            catch (Exception exception) when (
                exception is IOException or
                UnauthorizedAccessException or
                ArgumentException or
                InvalidDataException or
                JsonException or
                DbUpdateException or
                DbException)
            {
                logger.LogError(
                    exception,
                    "Failed to import stage {StageId} from {Output}.",
                    entry.StageId,
                    entry.Output);
                failures.Add(new StageImportFailure(
                    entry.StageId,
                    entry.Output!,
                    exception.Message));
            }
        }

        return new StageImportReport(
            manifest.CompilerVersion,
            manifest.SourceRevision,
            imported,
            updated,
            unchanged,
            skipped,
            failures);
    }

    private static StageImportManifest ParseManifest(JsonElement root)
    {
        if (root.ValueKind != JsonValueKind.Object)
        {
            throw new InvalidDataException("Manifest root must be a JSON object.");
        }

        var compilerVersion = RequiredString(root, "compiler_version");
        if (!string.Equals(compilerVersion, SupportedCompilerVersion, StringComparison.Ordinal))
        {
            throw new InvalidDataException(
                $"Unsupported stage compiler version '{compilerVersion}'. Expected '{SupportedCompilerVersion}'.");
        }

        var schemaVersion = RequiredString(root, "schema_version");
        if (!string.Equals(schemaVersion, SupportedSchemaVersion, StringComparison.Ordinal))
        {
            throw new InvalidDataException(
                $"Unsupported stage compiler schema version '{schemaVersion}'. Expected '{SupportedSchemaVersion}'.");
        }

        var sourceRevision = RequiredString(root, "source_revision");
        if (sourceRevision.Length > 40)
        {
            throw new InvalidDataException("Manifest source_revision must not exceed 40 characters.");
        }

        if (!root.TryGetProperty("stages", out var stages) ||
            stages.ValueKind != JsonValueKind.Array)
        {
            throw new InvalidDataException("Manifest stages must be an array.");
        }

        var entries = new List<StageManifestEntry>();
        var stageIds = new HashSet<string>(StringComparer.Ordinal);
        foreach (var stage in stages.EnumerateArray())
        {
            if (stage.ValueKind != JsonValueKind.Object)
            {
                throw new InvalidDataException("Each manifest stage entry must be an object.");
            }

            var stageId = RequiredString(stage, "stage_id");
            if (!stageIds.Add(stageId))
            {
                throw new InvalidDataException($"Manifest contains duplicate stage_id '{stageId}'.");
            }

            var status = RequiredString(stage, "status");
            if (status is not ("complete" or "partial" or "skipped"))
            {
                throw new InvalidDataException(
                    $"Stage '{stageId}' has unsupported status '{status}'.");
            }

            ValidateDiagnostics(stage);
            var output = NullableString(stage, "output");
            var sha256 = NullableString(stage, "sha256");

            if (status == "skipped")
            {
                if (output is not null || sha256 is not null)
                {
                    throw new InvalidDataException(
                        $"Skipped stage '{stageId}' must not declare output or sha256.");
                }
            }
            else
            {
                if (output is null || sha256 is null)
                {
                    throw new InvalidDataException(
                        $"Stage '{stageId}' with status '{status}' requires output and sha256.");
                }

                if (sha256.Length != 64 || !sha256.All(Uri.IsHexDigit))
                {
                    throw new InvalidDataException(
                        $"Stage '{stageId}' has an invalid SHA-256 value.");
                }
            }

            entries.Add(new StageManifestEntry(stageId, status, output, sha256));
        }

        return new StageImportManifest(compilerVersion, sourceRevision, entries);
    }

    private static void ValidateDiagnostics(JsonElement stage)
    {
        if (!stage.TryGetProperty("diagnostics", out var diagnostics) ||
            diagnostics.ValueKind != JsonValueKind.Array)
        {
            throw new InvalidDataException("Each manifest stage entry must contain a diagnostics array.");
        }

        foreach (var diagnostic in diagnostics.EnumerateArray())
        {
            if (diagnostic.ValueKind != JsonValueKind.String)
            {
                throw new InvalidDataException("Manifest diagnostics must contain only strings.");
            }
        }
    }

    private static StageMetadata ParseStageMetadata(JsonElement root, string expectedStageId)
    {
        if (root.ValueKind != JsonValueKind.Object ||
            !root.TryGetProperty("metadata", out var metadata) ||
            metadata.ValueKind != JsonValueKind.Object)
        {
            throw new InvalidDataException(
                $"Stage '{expectedStageId}' must contain a metadata object.");
        }

        var schemaVersion = RequiredString(root, "schema_version");
        if (!string.Equals(schemaVersion, SupportedSchemaVersion, StringComparison.Ordinal))
        {
            throw new InvalidDataException(
                $"Stage '{expectedStageId}' has unsupported schema_version '{schemaVersion}'.");
        }

        var stageId = RequiredString(metadata, "id");
        if (!string.Equals(stageId, expectedStageId, StringComparison.Ordinal))
        {
            throw new InvalidDataException(
                $"Stage metadata id '{stageId}' does not match manifest stage_id '{expectedStageId}'.");
        }

        return new StageMetadata(
            NullableString(metadata, "code"),
            NullableString(metadata, "name"),
            NullableString(metadata, "type"));
    }

    private static string ResolveOutputPath(string rootPath, string output)
    {
        if (Path.IsPathRooted(output))
        {
            throw new InvalidDataException("Manifest output paths must be relative to the input directory.");
        }

        var fullPath = Path.GetFullPath(Path.Combine(rootPath, output));
        var rootPrefix = Path.EndsInDirectorySeparator(rootPath)
            ? rootPath
            : rootPath + Path.DirectorySeparatorChar;
        var comparison = OperatingSystem.IsWindows()
            ? StringComparison.OrdinalIgnoreCase
            : StringComparison.Ordinal;

        if (!fullPath.StartsWith(rootPrefix, comparison))
        {
            throw new InvalidDataException("Manifest output path escapes the input directory.");
        }

        return fullPath;
    }

    private static string RequiredString(JsonElement element, string propertyName)
    {
        if (!element.TryGetProperty(propertyName, out var property) ||
            property.ValueKind != JsonValueKind.String ||
            string.IsNullOrWhiteSpace(property.GetString()))
        {
            throw new InvalidDataException(
                $"Required manifest/document field '{propertyName}' is missing or invalid.");
        }

        return property.GetString()!;
    }

    private static string? NullableString(JsonElement element, string propertyName)
    {
        if (!element.TryGetProperty(propertyName, out var property))
        {
            throw new InvalidDataException($"Required field '{propertyName}' is missing.");
        }

        return property.ValueKind switch
        {
            JsonValueKind.Null => null,
            JsonValueKind.String => property.GetString(),
            _ => throw new InvalidDataException(
                $"Field '{propertyName}' must be a string or null.")
        };
    }

    private sealed record StageImportManifest(
        string CompilerVersion,
        string SourceRevision,
        IReadOnlyList<StageManifestEntry> Entries);

    private sealed record StageManifestEntry(
        string StageId,
        string Status,
        string? Output,
        string? Sha256);

    private sealed record StageMetadata(string? Code, string? Name, string? Category);
}
