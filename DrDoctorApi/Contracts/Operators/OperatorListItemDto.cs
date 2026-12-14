namespace DrDoctorApi.Contracts.Operators;

public sealed record OperatorListItemDto(
    string OperatorId,
    string Name,
    string Appellation,
    short Rarity,
    string Profession,
    string SubProfessionId,
    string Position,
    IReadOnlyList<string> Tags,
    string? AvatarUrl,
    string Status,
    int SchemaVersion,
    string? SourceRevision,
    DateTimeOffset UpdatedAt);
