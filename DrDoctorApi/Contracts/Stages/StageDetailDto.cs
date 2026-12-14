using System.Text.Json;

namespace DrDoctorApi.Contracts.Stages;

public sealed record StageDetailDto(
    string StageId,
    string? Code,
    string? Name,
    string? Category,
    string Status,
    JsonElement Data,
    int SchemaVersion,
    string SourceRevision,
    string ContentHash,
    DateTimeOffset UpdatedAt);
