using System.Data.Common;
using System.Text.Json;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.GameData.Import;

public sealed class OperatorDataImporter(
    IDbContextFactory<ApplicationDbContext> dbContextFactory,
    ILogger<OperatorDataImporter> logger)
{
    private const string SupportedCompilerVersion = "0.1.0";
    public const int SupportedOperatorSchemaVersion = 1;
    private const int MaximumOperatorIdLength = 100;
    private const int MaximumNameLength = 150;
    private const int MaximumAppellationLength = 150;
    private const int MaximumProfessionLength = 50;
    private const int MaximumSubProfessionIdLength = 100;
    private const int MaximumPositionLength = 30;

    public async Task<OperatorImportReport> ImportAsync(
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
        var failures = new List<OperatorImportFailure>();

        foreach (var entry in manifest.Entries)
        {
            cancellationToken.ThrowIfCancellationRequested();

            if (entry.Status == "skipped")
            {
                skipped++;
                continue;
            }

            if (entry.Status == "failed")
            {
                var reason = entry.Diagnostics.Count > 0
                    ? string.Join("; ", entry.Diagnostics)
                    : "Compiler reported operator compilation failure.";
                logger.LogWarning(
                    "Skipping compiler-failed operator {OperatorId}: {Reason}",
                    entry.OperatorId,
                    reason);
                failures.Add(new OperatorImportFailure(
                    entry.OperatorId,
                    entry.Output ?? string.Empty,
                    reason));
                continue;
            }

            try
            {
                if (entry.OperatorId.Length > MaximumOperatorIdLength)
                {
                    throw new InvalidDataException(
                        $"Operator ID '{entry.OperatorId}' exceeds maximum length of {MaximumOperatorIdLength}.");
                }

                var outputPath = ManifestPathHelper.ResolveOutputPath(rootPath, entry.Output!);
                var expectedFilename = $"{entry.OperatorId}.json";
                var actualFilename = Path.GetFileName(outputPath);
                if (!string.Equals(actualFilename, expectedFilename, StringComparison.Ordinal))
                {
                    throw new InvalidDataException(
                        $"Operator output filename '{actualFilename}' does not match manifest operator_id '{entry.OperatorId}'.");
                }

                var operatorBytes = await File.ReadAllBytesAsync(outputPath, cancellationToken);
                var contentHash = ManifestPathHelper.ComputeSha256Hex(operatorBytes);
                if (!string.Equals(contentHash, entry.Sha256, StringComparison.OrdinalIgnoreCase))
                {
                    throw new InvalidDataException("Operator file SHA-256 does not match the manifest.");
                }

                using var operatorDocument = JsonDocument.Parse(operatorBytes);
                var metadata = ParseOperatorDocument(operatorDocument.RootElement, entry.OperatorId);

                await using var context = await dbContextFactory.CreateDbContextAsync(cancellationToken);
                var existing = await context.Operators.SingleOrDefaultAsync(
                    op => op.Id == entry.OperatorId,
                    cancellationToken);

                if (existing is not null &&
                    existing.ContentHash == contentHash &&
                    existing.Status == entry.Status &&
                    existing.SchemaVersion == SupportedOperatorSchemaVersion &&
                    existing.SourceRevision == manifest.SourceRevision &&
                    existing.Name == metadata.Name &&
                    existing.Appellation == metadata.Appellation &&
                    existing.Rarity == metadata.Rarity &&
                    existing.Profession == metadata.Profession &&
                    existing.SubProfessionId == metadata.SubProfessionId &&
                    existing.Position == metadata.Position &&
                    existing.AvatarUrl == metadata.AvatarUrl &&
                    existing.Tags.SequenceEqual(metadata.Tags, StringComparer.Ordinal))
                {
                    unchanged++;
                    continue;
                }

                var now = DateTimeOffset.UtcNow;
                if (existing is null)
                {
                    var op = new Operator
                    {
                        Id = entry.OperatorId,
                        Name = metadata.Name,
                        Appellation = metadata.Appellation,
                        Rarity = metadata.Rarity,
                        Profession = metadata.Profession,
                        SubProfessionId = metadata.SubProfessionId,
                        Position = metadata.Position,
                        Tags = metadata.Tags,
                        AvatarUrl = metadata.AvatarUrl,
                        Data = operatorDocument.RootElement.Clone(),
                        Status = entry.Status,
                        ContentHash = contentHash,
                        SchemaVersion = SupportedOperatorSchemaVersion,
                        SourceRevision = manifest.SourceRevision,
                        UpdatedAt = now
                    };
                    context.Operators.Add(op);
                }
                else
                {
                    existing.Name = metadata.Name;
                    existing.Appellation = metadata.Appellation;
                    existing.Rarity = metadata.Rarity;
                    existing.Profession = metadata.Profession;
                    existing.SubProfessionId = metadata.SubProfessionId;
                    existing.Position = metadata.Position;
                    existing.Tags = metadata.Tags;
                    existing.AvatarUrl = metadata.AvatarUrl;
                    existing.Data = operatorDocument.RootElement.Clone();
                    existing.Status = entry.Status;
                    existing.ContentHash = contentHash;
                    existing.SchemaVersion = SupportedOperatorSchemaVersion;
                    existing.SourceRevision = manifest.SourceRevision;
                    existing.UpdatedAt = now;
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
                    "Failed to import operator {OperatorId} from {Output}.",
                    entry.OperatorId,
                    entry.Output);
                failures.Add(new OperatorImportFailure(
                    entry.OperatorId,
                    entry.Output ?? string.Empty,
                    exception.Message));
            }
        }

        return new OperatorImportReport(
            manifest.CompilerVersion,
            SupportedOperatorSchemaVersion,
            manifest.SourceRevision,
            imported,
            updated,
            unchanged,
            skipped,
            failures);
    }

    private static OperatorImportManifest ParseManifest(JsonElement root)
    {
        if (root.ValueKind != JsonValueKind.Object)
        {
            throw new InvalidDataException("Manifest root must be a JSON object.");
        }

        var compilerVersion = RequiredString(root, "compiler_version");
        if (!string.Equals(compilerVersion, SupportedCompilerVersion, StringComparison.Ordinal))
        {
            throw new InvalidDataException(
                $"Unsupported compiler version '{compilerVersion}'. Expected '{SupportedCompilerVersion}'.");
        }

        if (!root.TryGetProperty("operator_schema_version", out var schemaElement) ||
            schemaElement.ValueKind != JsonValueKind.Number ||
            !schemaElement.TryGetInt32(out var operatorSchemaVersion))
        {
            throw new InvalidDataException(
                "Manifest 'operator_schema_version' is missing or not a valid integer.");
        }

        if (operatorSchemaVersion != SupportedOperatorSchemaVersion)
        {
            throw new InvalidDataException(
                $"Unsupported operator schema version '{operatorSchemaVersion}'. Expected '{SupportedOperatorSchemaVersion}'.");
        }

        var sourceRevision = OptionalNullableString(root, "source_revision");
        if (sourceRevision is not null && sourceRevision.Length > 40)
        {
            throw new InvalidDataException("Manifest source_revision must not exceed 40 characters.");
        }

        if (!root.TryGetProperty("operators", out var operators) ||
            operators.ValueKind != JsonValueKind.Array)
        {
            throw new InvalidDataException("Manifest operators must be an array.");
        }

        var entries = new List<OperatorManifestEntry>();
        var operatorIds = new HashSet<string>(StringComparer.Ordinal);
        foreach (var op in operators.EnumerateArray())
        {
            if (op.ValueKind != JsonValueKind.Object)
            {
                throw new InvalidDataException("Each manifest operator entry must be an object.");
            }

            var operatorId = RequiredString(op, "operator_id");
            if (!operatorIds.Add(operatorId))
            {
                throw new InvalidDataException($"Manifest contains duplicate operator_id '{operatorId}'.");
            }

            var status = RequiredString(op, "status");
            if (status is not ("complete" or "partial" or "skipped" or "failed"))
            {
                throw new InvalidDataException(
                    $"Operator '{operatorId}' has unsupported status '{status}'.");
            }

            var diagnostics = ReadDiagnostics(op);
            var output = OptionalNullableString(op, "output");
            var sha256 = OptionalNullableString(op, "sha256");

            if (status == "skipped")
            {
                if (output is not null || sha256 is not null)
                {
                    throw new InvalidDataException(
                        $"Skipped operator '{operatorId}' must not declare output or sha256.");
                }
            }
            else if (status is "complete" or "partial")
            {
                if (string.IsNullOrWhiteSpace(output) || string.IsNullOrWhiteSpace(sha256))
                {
                    throw new InvalidDataException(
                        $"Operator '{operatorId}' with status '{status}' requires output and sha256.");
                }

                if (sha256.Length != 64 || !sha256.All(Uri.IsHexDigit))
                {
                    throw new InvalidDataException(
                        $"Operator '{operatorId}' has an invalid SHA-256 value.");
                }
            }

            entries.Add(new OperatorManifestEntry(operatorId, status, output, sha256, diagnostics));
        }

        return new OperatorImportManifest(compilerVersion, sourceRevision, entries);
    }

    private static IReadOnlyList<string> ReadDiagnostics(JsonElement entry)
    {
        if (!entry.TryGetProperty("diagnostics", out var diagnostics) ||
            diagnostics.ValueKind == JsonValueKind.Null)
        {
            return [];
        }

        if (diagnostics.ValueKind != JsonValueKind.Array)
        {
            throw new InvalidDataException(
                "Manifest operator diagnostics must be an array of strings or null.");
        }

        var result = new List<string>();
        foreach (var diagnostic in diagnostics.EnumerateArray())
        {
            if (diagnostic.ValueKind != JsonValueKind.String)
            {
                throw new InvalidDataException("Manifest diagnostics must contain only strings.");
            }

            result.Add(diagnostic.GetString()!);
        }

        return result;
    }

    private static OperatorMetadata ParseOperatorDocument(JsonElement root, string expectedOperatorId)
    {
        if (root.ValueKind != JsonValueKind.Object)
        {
            throw new InvalidDataException($"Operator '{expectedOperatorId}' document must be a JSON object.");
        }

        if (!root.TryGetProperty("schema_version", out var schemaElement) ||
            schemaElement.ValueKind != JsonValueKind.Number ||
            !schemaElement.TryGetInt32(out var schemaVersion))
        {
            throw new InvalidDataException(
                $"Operator '{expectedOperatorId}' must contain an integer schema_version.");
        }

        if (schemaVersion != SupportedOperatorSchemaVersion)
        {
            throw new InvalidDataException(
                $"Operator '{expectedOperatorId}' has unsupported schema_version '{schemaVersion}'.");
        }

        var operatorId = RequiredString(root, "operator_id");
        if (!string.Equals(operatorId, expectedOperatorId, StringComparison.Ordinal))
        {
            throw new InvalidDataException(
                $"Operator document operator_id '{operatorId}' does not match manifest operator_id '{expectedOperatorId}'.");
        }

        var name = RequiredBoundedString(root, "name", MaximumNameLength);
        var appellation = RequiredBoundedString(root, "appellation", MaximumAppellationLength);
        var profession = RequiredBoundedString(root, "profession", MaximumProfessionLength);
        var subProfessionId = RequiredBoundedString(root, "sub_profession_id", MaximumSubProfessionIdLength);
        var position = RequiredBoundedString(root, "position", MaximumPositionLength);

        if (!root.TryGetProperty("rarity", out var rarityElement) ||
            rarityElement.ValueKind != JsonValueKind.Number ||
            !rarityElement.TryGetInt32(out var rarityInt) ||
            rarityInt is < short.MinValue or > short.MaxValue)
        {
            throw new InvalidDataException(
                $"Operator '{expectedOperatorId}' has a missing or invalid rarity.");
        }

        if (!root.TryGetProperty("tags", out var tagsElement) ||
            tagsElement.ValueKind != JsonValueKind.Array)
        {
            throw new InvalidDataException($"Operator '{expectedOperatorId}' must contain a tags array.");
        }

        var tags = new List<string>();
        foreach (var tag in tagsElement.EnumerateArray())
        {
            if (tag.ValueKind != JsonValueKind.String || tag.GetString() is null)
            {
                throw new InvalidDataException($"Operator '{expectedOperatorId}' tags must contain only strings.");
            }

            tags.Add(tag.GetString()!);
        }

        if (!root.TryGetProperty("phases", out var phasesElement) ||
            phasesElement.ValueKind != JsonValueKind.Array)
        {
            throw new InvalidDataException($"Operator '{expectedOperatorId}' must contain a phases array.");
        }

        if (!root.TryGetProperty("skills", out var skillsElement) ||
            skillsElement.ValueKind != JsonValueKind.Array)
        {
            throw new InvalidDataException($"Operator '{expectedOperatorId}' must contain a skills array.");
        }

        foreach (var skill in skillsElement.EnumerateArray())
        {
            if (skill.ValueKind != JsonValueKind.Object)
            {
                throw new InvalidDataException($"Operator '{expectedOperatorId}' skills must be objects.");
            }

            _ = RequiredString(skill, "skill_id");
            _ = OptionalNullableString(skill, "icon_url");
        }

        if (!root.TryGetProperty("assets", out var assetsElement) ||
            assetsElement.ValueKind != JsonValueKind.Object)
        {
            throw new InvalidDataException($"Operator '{expectedOperatorId}' must contain an assets object.");
        }

        var avatarUrl = OptionalNullableString(assetsElement, "avatar_url");

        return new OperatorMetadata(
            name,
            appellation,
            (short)rarityInt,
            profession,
            subProfessionId,
            position,
            tags.ToArray(),
            avatarUrl);
    }

    private static string RequiredBoundedString(JsonElement element, string propertyName, int maxLength)
    {
        var value = RequiredString(element, propertyName);
        if (value.Length > maxLength)
        {
            throw new InvalidDataException(
                $"Field '{propertyName}' exceeds maximum length of {maxLength} characters.");
        }

        return value;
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

    private static string? OptionalNullableString(JsonElement element, string propertyName)
    {
        if (!element.TryGetProperty(propertyName, out var property))
        {
            return null;
        }

        return property.ValueKind switch
        {
            JsonValueKind.Null => null,
            JsonValueKind.String => property.GetString(),
            _ => throw new InvalidDataException(
                $"Field '{propertyName}' must be a string or null.")
        };
    }

    private sealed record OperatorImportManifest(
        string CompilerVersion,
        string? SourceRevision,
        IReadOnlyList<OperatorManifestEntry> Entries);

    private sealed record OperatorManifestEntry(
        string OperatorId,
        string Status,
        string? Output,
        string? Sha256,
        IReadOnlyList<string> Diagnostics);

    private sealed record OperatorMetadata(
        string Name,
        string Appellation,
        short Rarity,
        string Profession,
        string SubProfessionId,
        string Position,
        string[] Tags,
        string? AvatarUrl);
}
