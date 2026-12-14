using System.Text.Json;

namespace DrDoctorApi.Contracts.Operators;

public sealed record OperatorDetailDto(
    string OperatorId,
    string Name,
    string Appellation,
    short Rarity,
    string Profession,
    string SubProfessionId,
    string Position,
    IReadOnlyList<string> Tags,
    string? AvatarUrl,
    JsonElement Data,
    string Status,
    int SchemaVersion,
    string? SourceRevision,
    string ContentHash,
    DateTimeOffset UpdatedAt);
